from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.schemas import AnalyzeGrowthRequest, AnalyzeGrowthResponse
from app.services.growth_analysis import analyze_growth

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
