"""轻量 .env 加载器：无第三方依赖，启动时把 .env 中的键值注入环境变量。

查找顺序（存在即加载，已存在的环境变量不覆盖）：
1. backend/.env
2. 项目根目录 .env（backend 的上一级）
"""

from __future__ import annotations

import os
from pathlib import Path


def _parse_and_apply(path: Path) -> None:
    for raw in path.read_text(encoding="utf-8").splitlines():
        line = raw.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        key, _, value = line.partition("=")
        key = key.strip()
        value = value.strip().strip('"').strip("'")
        if key and key not in os.environ:
            os.environ[key] = value


def load_env_files() -> None:
    backend_dir = Path(__file__).resolve().parent.parent  # .../backend
    candidates = [backend_dir / ".env", backend_dir.parent / ".env"]
    for path in candidates:
        if path.is_file():
            _parse_and_apply(path)
