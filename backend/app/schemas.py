from datetime import date
from typing import Literal

from pydantic import BaseModel, Field


class GrowthPointIn(BaseModel):
    date: date
    weight_kg: float | None = None
    height_cm: float | None = None
    head_cm: float | None = None


class DietSummaryIn(BaseModel):
    date: date
    meal_type: str
    note: str | None = None


class AnalyzeGrowthRequest(BaseModel):
    child_name: str | None = None
    sex: Literal["male", "female"]
    birth_date: date
    growth_points: list[GrowthPointIn] = Field(default_factory=list)
    recent_diet: list[DietSummaryIn] = Field(default_factory=list)
    locale: str = "zh-CN"


class AnalyzeGrowthResponse(BaseModel):
    summary: str
    suggestions: list[str]
    disclaimer: str = "本分析仅供参考，不能替代医疗机构的专业诊断。如有疑虑请咨询儿科医生。"
    source: Literal["openai", "heuristic"] = "heuristic"
