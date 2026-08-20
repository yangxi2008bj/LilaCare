"""成长分析：优先走真实大模型，未配置密钥时回退到本地启发式规则。

大模型走 OpenAI 兼容协议（火山方舟 Ark 完全兼容），环境变量（ARK_* 优先，OPENAI_* 兜底）：
- ARK_API_KEY / OPENAI_API_KEY     必填，API Key
- ARK_MODEL / OPENAI_MODEL         可选，默认 doubao-1-5-pro-32k-250115
- ARK_BASE_URL / OPENAI_BASE_URL   可选，默认火山方舟 https://ark.cn-beijing.volces.com/api/v3
"""

from __future__ import annotations

import os
from datetime import date

import httpx

from app.schemas import AnalyzeGrowthRequest, AnalyzeGrowthResponse


def _sex_label(sex: str) -> str:
    return "男" if sex == "male" else "女"


def _llm_config() -> tuple[str, str, str]:
    """解析大模型配置：(api_key, base_url, model)。ARK_* 优先，OPENAI_* 兜底。"""
    api_key = (os.getenv("ARK_API_KEY") or os.getenv("OPENAI_API_KEY") or "").strip()
    base_url = (
        os.getenv("ARK_BASE_URL")
        or os.getenv("OPENAI_BASE_URL")
        or "https://ark.cn-beijing.volces.com/api/v3"
    ).rstrip("/")
    model = (
        os.getenv("ARK_MODEL")
        or os.getenv("OPENAI_MODEL")
        or "doubao-1-5-pro-32k-250115"
    )
    return api_key, base_url, model


def _build_growth_lines(req: AnalyzeGrowthRequest) -> list[str]:
    lines: list[str] = []
    for p in sorted(req.growth_points, key=lambda x: x.date):
        parts = [p.date.isoformat()]
        if p.weight_kg is not None:
            parts.append(f"体重{p.weight_kg}kg")
        if p.height_cm is not None:
            parts.append(f"身高{p.height_cm}cm")
        if p.head_cm is not None:
            parts.append(f"头围{p.head_cm}cm")
        lines.append("，".join(parts))
    return lines


def _build_prompt(req: AnalyzeGrowthRequest) -> str:
    """把宝宝的全部记录（生长、饮食、里程碑、疫苗、体检）拼进 prompt。"""
    growth_lines = _build_growth_lines(req)

    diet_lines = [
        f"{d.date}:{d.meal_type}" + (f"({d.note})" if d.note else "")
        for d in req.recent_diet[:40]
    ]

    milestone_lines = [
        f"{m.achieved_date}:{m.name}"
        for m in sorted(req.milestones, key=lambda x: x.achieved_date)
    ]

    vaccination_lines = [
        f"{v.date_given}:{v.name} 第{v.dose}剂"
        for v in sorted(req.vaccinations, key=lambda x: x.date_given)
    ]

    checkup_lines = [
        f"{c.date_done}:{c.name}"
        for c in sorted(req.checkups, key=lambda x: x.date_done)
    ]

    def block(title: str, items: list[str]) -> str:
        return f"{title}：\n" + ("\n".join(items) if items else "无")

    return (
        "你是儿科营养与生长发育顾问。用户记录的是0-2岁婴幼儿的生长、饮食、发育里程碑、"
        "疫苗接种与儿保体检数据。\n"
        "请用简体中文，结合下面的【全部】记录做综合解读，输出：\n"
        "1) 生长曲线趋势解读（体重/身高/头围）：请务必对照【WHO 儿童生长标准】"
        "（0-2岁按性别的月龄生长曲线），对每一项已记录的指标（体重、身高/身长、头围）"
        "结合宝宝的月龄给出所处的百分位区间（例如「约 P25–P50」「接近 P50」「介于 P50–P75 之间」等），"
        "说明它相对同性别同月龄宝宝处于偏低/中等/偏高的位置，并解读随时间变化的趋势"
        "（是否稳定沿着某一百分位带增长，还是出现跨百分位的上升或下降）；\n"
        "2) 饮食结构与喂养观察；\n"
        "3) 发育里程碑是否符合月龄预期；\n"
        "4) 疫苗与体检的完成情况及后续提醒；\n"
        "5) 3-5 条个性化养育建议（饮食、睡眠、监测、就医时机）。\n"
        "百分位判断以 WHO 标准为参考并给出合理的估计区间；不要编造具体到小数点的数值，"
        "用区间或「约」来表达估计。语气亲切、避免恐吓；若某类数据缺失请温和提示继续记录，"
        "不要编造未记录的数据。\n\n"
        f"宝宝：{req.child_name or '宝宝'}，性别{_sex_label(req.sex)}，出生日{req.birth_date}。\n"
        f"{block('生长测量记录', growth_lines)}\n"
        f"{block('饮食记录', diet_lines)}\n"
        f"{block('发育里程碑', milestone_lines)}\n"
        f"{block('疫苗接种记录', vaccination_lines)}\n"
        f"{block('儿保体检记录', checkup_lines)}\n"
    )


async def analyze_with_openai(req: AnalyzeGrowthRequest, api_key: str) -> str | None:
    prompt = _build_prompt(req)
    _, base_url, model = _llm_config()

    async with httpx.AsyncClient(timeout=60.0) as client:
        r = await client.post(
            f"{base_url}/chat/completions",
            headers={
                "Authorization": f"Bearer {api_key}",
                "Content-Type": "application/json",
            },
            json={
                "model": model,
                "messages": [
                    {
                        "role": "system",
                        "content": "你只输出对用户有帮助的简短中文说明，不使用 Markdown 标题。",
                    },
                    {"role": "user", "content": prompt},
                ],
                "temperature": 0.4,
                "max_tokens": 3000,
            },
        )
        r.raise_for_status()
        data = r.json()
        return data["choices"][0]["message"]["content"].strip()


def age_months_on(birth: date, on: date) -> float:
    days = (on - birth).days
    return round(days / 30.44, 1)


def heuristic_analysis(req: AnalyzeGrowthRequest) -> AnalyzeGrowthResponse:
    pts = sorted(req.growth_points, key=lambda x: x.date)
    if not pts:
        return AnalyzeGrowthResponse(
            summary="目前还没有生长测量记录。建议定期记录体重与身高，便于观察生长曲线是否在正常范围内波动。",
            suggestions=[
                "可在每次体检或每月固定一天测量并录入",
                "0-2岁阶段身高体重变化较快，连续记录比单次数值更重要",
            ],
            source="heuristic",
        )

    last = pts[-1]
    age_m = age_months_on(req.birth_date, last.date)
    parts = []

    w = [p for p in pts if p.weight_kg is not None]
    if len(w) >= 2:
        deltas = [
            w[i].weight_kg - w[i - 1].weight_kg  # type: ignore
            for i in range(1, len(w))
        ]
        if all(d >= 0 for d in deltas):
            parts.append("体重整体呈上升态势，符合婴幼儿正常生长方向。")
        elif any(d < 0 for d in deltas[-2:]):
            parts.append("近期体重有波动。单次下降可能与测量误差、生病或进食有关，建议结合宝宝精神状况与下次测量综合判断。")

    h = [p for p in pts if p.height_cm is not None]
    if len(h) >= 2:
        parts.append("身高记录有助于观察长期趋势，建议保持同一测量时段与方法。")

    if not parts:
        parts.append(
            f"已在约 {age_m} 月龄时点有记录。数据仍较少，继续记录可形成更清晰的个人生长曲线。"
        )

    if req.milestones:
        parts.append(f"已记录 {len(req.milestones)} 项发育里程碑，可对照月龄观察进度。")
    if req.vaccinations:
        parts.append(f"已登记 {len(req.vaccinations)} 剂疫苗接种记录。")

    summary = " ".join(parts)
    suggestions = [
        "每天记录主要进餐类型（母乳/配方/辅食）可帮助回顾营养结构",
        "生长曲线看「自己的趋势」比单次跟别家宝宝对比更有意义",
        "体检时可将 App 内曲线出示给医生辅助沟通",
        "按国家免疫规划时间表及时接种并记录疫苗",
    ]

    if req.recent_diet:
        suggestions.insert(
            0, "您已记录饮食，可与生长数据对照观察进食与体重的关系（仅供参考）。"
        )

    return AnalyzeGrowthResponse(summary=summary, suggestions=suggestions, source="heuristic")


def _split_suggestions(text: str) -> list[str]:
    bullets: list[str] = []
    for line in text.replace("。", "。\n").split("\n"):
        line = line.strip().lstrip("0123456789.-、)） ")
        if len(line) > 8 and len(bullets) < 6:
            bullets.append(line[:200])
    return bullets


async def analyze_growth(req: AnalyzeGrowthRequest) -> AnalyzeGrowthResponse:
    key, _, _ = _llm_config()
    if key:
        text = await analyze_with_openai(req, key)
        if text:
            bullets = _split_suggestions(text)
            return AnalyzeGrowthResponse(
                summary=text[:1200] if len(text) > 1200 else text,
                suggestions=bullets[:5] or ["保持规律记录，必要时咨询儿科医生。"],
                source="openai",
            )

    return heuristic_analysis(req)
