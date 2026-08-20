from typing import Any

from fastapi import Body, FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware

from app.config import load_env_files
from app.schemas import (
    AnalyzeGrowthRequest,
    AnalyzeGrowthResponse,
    AuthRequest,
    AuthResponse,
)
from app.services import data_store, user_store
from app.services.growth_analysis import analyze_growth

# 启动时加载 .env（大模型 API Key 等环境变量）
load_env_files()

app = FastAPI(title="LilaCare API", version="1.0.0")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.get("/health")
async def health():
    return {"status": "ok", "service": "lilacare-api"}


@app.post("/api/v1/analyze-growth", response_model=AnalyzeGrowthResponse)
async def post_analyze_growth(body: AnalyzeGrowthRequest) -> AnalyzeGrowthResponse:
    """基于生长点与饮食摘要生成 AI / 启发式分析。"""
    return await analyze_growth(body)


@app.post("/api/v1/auth/register", response_model=AuthResponse)
async def post_register(body: AuthRequest) -> AuthResponse:
    """注册新账号，账号信息持久化到后端 users.json。"""
    result = user_store.register(body.username, body.password)
    if not result.ok:
        raise HTTPException(
            status_code=400,
            detail={"code": result.error_code, "message": result.error_message},
        )
    return AuthResponse(user_id=result.user_id, username=result.username)


@app.post("/api/v1/auth/login", response_model=AuthResponse)
async def post_login(body: AuthRequest) -> AuthResponse:
    """校验账号，成功返回用户信息。"""
    result = user_store.login(body.username, body.password)
    if not result.ok:
        raise HTTPException(
            status_code=401,
            detail={"code": result.error_code, "message": result.error_message},
        )
    return AuthResponse(user_id=result.user_id, username=result.username)


@app.get("/api/v1/data/{user_id}")
async def get_user_data(user_id: str) -> dict[str, Any]:
    """读取该用户的全部业务数据文档。"""
    try:
        return data_store.load(user_id)
    except ValueError:
        raise HTTPException(status_code=400, detail="invalid user_id")


@app.put("/api/v1/data/{user_id}")
async def put_user_data(
    user_id: str, payload: dict[str, Any] = Body(...)
) -> dict[str, str]:
    """整份覆盖保存该用户的业务数据文档。"""
    try:
        data_store.save(user_id, payload)
    except ValueError:
        raise HTTPException(status_code=400, detail="invalid user_id")
    return {"status": "ok"}
