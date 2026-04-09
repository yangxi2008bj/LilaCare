"""成长曲线分析：可选 OpenAI，否则使用轻量启发式规则。"""

from __future__ import annotations

import os
from datetime import date

import httpx

from app.schemas import AnalyzeGrowthRequest, AnalyzeGrowthResponse


async def analyze_with_openai(req: AnalyzeGrowthRequest, api_key: str) -> str | None:
    if not api_key or not req.growth_points:
        return None

    lines = []
    for p in sorted(req.growth_points, key=lambda x: x.date):
        parts = [p.date.isoformat()]
        if p.weight_kg is not None:
            parts.append(f"体重{p.weight_kg}kg")
        if p.height_cm is not None:
            parts.append(f"身高{p.height_cm}cm")
        if p.head_cm is not None:
            parts.append(f"头围{p.head_cm}cm")
        lines.append("，".join(parts))

    diet_lines = [
        f"{d.date}:{d.meal_type}" + (f"({d.note})" if d.note else "")
        for d in req.recent_diet[:14]
    ]

    prompt = f"""你是儿科营养与生长发育顾问。用户记录的是0-2岁婴幼儿的生长与饮食数据。
请用简体中文给出：1) 对生长曲线趋势的通俗解读 2) 2-4条养育建议（饮食、睡眠、监测）。
语气亲切、避免恐吓；若数据不足请说明需要继续记录。
宝宝：{req.child_name or '宝宝'}，性别{'男' if req.sex == 'male' else '女'}，出生日{req.birth_date}。
测量记录：
{chr(10).join(lines)}
近期饮食摘要：
{chr(10).join(diet_lines) if diet_lines else '无'}
"""

    try:
        async with httpx.AsyncClient(timeout=60.0) as client:
            r = await client.post(
                "https://api.openai.com/v1/chat/completions",
                headers={
                    "Authorization": f"Bearer {api_key}",
                    "Content-Type": "application/json",
                },
                json={
                    "model": os.getenv("OPENAI_MODEL", "gpt-4o-mini"),
                    "messages": [
                        {
                            "role": "system",
                            "content": "你只输出对用户有帮助的简短中文说明，不使用 Markdown 标题。",
                        },
                        {"role": "user", "content": prompt},
                    ],
                    "temperature": 0.4,
                },
            )
            r.raise_for_status()
            data = r.json()
            return data["choices"][0]["message"]["content"].strip()
    except Exception:
        return None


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

    summary = " ".join(parts)
    suggestions = [
        "每天记录主要进餐类型（母乳/配方/辅食）可帮助回顾营养结构",
        "生长曲线看「自己的趋势」比单次日别家宝宝对比更有意义",
        "体检时可将 App 内曲线出示给医生辅助沟通",
    ]

    if req.recent_diet:
        suggestions.insert(
            0, "您已记录饮食，可与生长数据对照观察进食与体重的关系（仅供参考）。"
        )

    return AnalyzeGrowthResponse(summary=summary, suggestions=suggestions, source="heuristic")


async def analyze_growth(req: AnalyzeGrowthRequest) -> AnalyzeGrowthResponse:
    key = os.getenv("OPENAI_API_KEY", "").strip()
    if key:
        text = await analyze_with_openai(req, key)
        if text:
            bullets: list[str] = []
            for line in text.replace("。", "。\n").split("\n"):
                line = line.strip().lstrip("0123456789.-、)） ")
                if len(line) > 8 and len(bullets) < 5:
                    bullets.append(line[:200])
            return AnalyzeGrowthResponse(
                summary=text[:800] if len(text) > 800 else text,
                suggestions=bullets[:4]
                or ["保持规律记录，必要时咨询儿科医生。"],
                source="openai",
            )

    return heuristic_analysis(req)
