"""用户业务数据文档存储：按 user_id 将整份数据 JSON 持久化到本地文件。

每个用户对应 backend/data/user_data/{user_id}.json，内容为前端 LilaCareStore
序列化后的完整数据（child / growth / diet / milestones / vaccinations 等）。
存储层不关心具体结构，只做整份文档的读写，因此前端数据模型演进时后端无需改动。

可用环境变量 LILACARE_DATA_DIR 覆盖数据目录。
"""

from __future__ import annotations

import json
import os
import re
import threading
from pathlib import Path
from typing import Any

_lock = threading.Lock()

# user_id 仅允许数字/字母/下划线/连字符，防止路径穿越
_SAFE_ID = re.compile(r"^[A-Za-z0-9_-]+$")


def _data_dir() -> Path:
    override = os.environ.get("LILACARE_DATA_DIR")
    if override:
        return Path(override)
    return Path(__file__).resolve().parents[2] / "data" / "user_data"


def _file_for(user_id: str) -> Path:
    if not _SAFE_ID.match(user_id):
        raise ValueError("invalid user_id")
    return _data_dir() / f"{user_id}.json"


def load(user_id: str) -> dict[str, Any]:
    """读取用户数据文档；不存在时返回空字典。"""
    path = _file_for(user_id)
    if not path.exists():
        return {}
    try:
        with path.open("r", encoding="utf-8") as f:
            data = json.load(f)
        return data if isinstance(data, dict) else {}
    except (json.JSONDecodeError, OSError):
        return {}


def save(user_id: str, data: dict[str, Any]) -> None:
    """原子写入用户数据文档。"""
    path = _file_for(user_id)
    with _lock:
        path.parent.mkdir(parents=True, exist_ok=True)
        tmp = path.with_suffix(".json.tmp")
        with tmp.open("w", encoding="utf-8") as f:
            json.dump(data, f, ensure_ascii=False, indent=2)
        tmp.replace(path)
