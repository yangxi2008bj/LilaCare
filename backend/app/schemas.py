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


class MilestoneIn(BaseModel):
    name: str
    achieved_date: date


class VaccinationIn(BaseModel):
    name: str
    dose: int
    date_given: date


class CheckupIn(BaseModel):
    name: str
    date_done: date


class AnalyzeGrowthRequest(BaseModel):
    child_name: str | None = None
    sex: Literal["male", "female"]
    birth_date: date
    growth_points: list[GrowthPointIn] = Field(default_factory=list)
    recent_diet: list[DietSummaryIn] = Field(default_factory=list)
    milestones: list[MilestoneIn] = Field(default_factory=list)
    vaccinations: list[VaccinationIn] = Field(default_factory=list)
    checkups: list[CheckupIn] = Field(default_factory=list)
    locale: str = "zh-CN"


class AnalyzeGrowthResponse(BaseModel):
    summary: str
    suggestions: list[str]
    disclaimer: str = "本分析仅供参考，不能替代医疗机构的专业诊断。如有疑虑请咨询儿科医生。"
    source: Literal["openai", "heuristic"] = "heuristic"


# ---------------- 账号认证 ----------------


class AuthRequest(BaseModel):
    username: str = Field(min_length=1, max_length=32)
    password: str = Field(min_length=1, max_length=128)


class AuthResponse(BaseModel):
    user_id: str
    username: str


class AuthError(BaseModel):
    code: Literal[
        "username_too_short",
        "password_too_short",
        "username_taken",
        "user_not_found",
        "wrong_password",
    ]
    message: str
