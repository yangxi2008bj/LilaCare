"""账号文件存储：用户名 + 加盐密码哈希持久化到本地 JSON 文件。

数据文件默认位于 backend/data/users.json，可用环境变量 LILACARE_USERS_FILE 覆盖。
密码永不明文存储，使用 PBKDF2-HMAC-SHA256 加盐哈希。
"""

from __future__ import annotations

import hashlib
import json
import os
import secrets
import threading
import time
from pathlib import Path
from typing import Any

_PBKDF2_ROUNDS = 120_000

# 并发写入保护
_lock = threading.Lock()


def _users_file() -> Path:
    override = os.environ.get("LILACARE_USERS_FILE")
    if override:
        return Path(override)
    # backend/data/users.json
    return Path(__file__).resolve().parents[2] / "data" / "users.json"


def _load_all() -> list[dict[str, Any]]:
    path = _users_file()
    if not path.exists():
        return []
    try:
        with path.open("r", encoding="utf-8") as f:
            data = json.load(f)
        if isinstance(data, list):
            return data
        return []
    except (json.JSONDecodeError, OSError):
        return []


def _save_all(users: list[dict[str, Any]]) -> None:
    path = _users_file()
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = path.with_suffix(".json.tmp")
    with tmp.open("w", encoding="utf-8") as f:
        json.dump(users, f, ensure_ascii=False, indent=2)
    tmp.replace(path)


def _hash_password(password: str, salt: str) -> str:
    dk = hashlib.pbkdf2_hmac(
        "sha256", password.encode("utf-8"), bytes.fromhex(salt), _PBKDF2_ROUNDS
    )
    return dk.hex()


class AuthResult:
    """认证结果：成功时 error 为 None，否则携带错误码与文案。"""

    def __init__(
        self,
        user_id: str | None = None,
        username: str | None = None,
        error_code: str | None = None,
        error_message: str | None = None,
    ) -> None:
        self.user_id = user_id
        self.username = username
        self.error_code = error_code
        self.error_message = error_message

    @property
    def ok(self) -> bool:
        return self.error_code is None


def register(username: str, password: str) -> AuthResult:
    name = username.strip()
    if len(name) < 2:
        return AuthResult(
            error_code="username_too_short", error_message="用户名至少 2 个字"
        )
    if len(password) < 4:
        return AuthResult(
            error_code="password_too_short", error_message="密码至少 4 位"
        )

    with _lock:
        users = _load_all()
        lower = name.lower()
        if any(u["username"].lower() == lower for u in users):
            return AuthResult(
                error_code="username_taken", error_message="该用户名已被注册"
            )

        user_id = str(int(time.time() * 1_000_000))
        salt = secrets.token_hex(16)
        users.append(
            {
                "id": user_id,
                "username": name,
                "salt": salt,
                "password_hash": _hash_password(password, salt),
            }
        )
        _save_all(users)

    return AuthResult(user_id=user_id, username=name)


def login(username: str, password: str) -> AuthResult:
    name = username.strip()
    lower = name.lower()
    users = _load_all()
    user = next((u for u in users if u["username"].lower() == lower), None)
    if user is None:
        return AuthResult(
            error_code="user_not_found", error_message="该用户名尚未注册"
        )
    if _hash_password(password, user["salt"]) != user["password_hash"]:
        return AuthResult(
            error_code="wrong_password", error_message="密码不正确"
        )
    return AuthResult(user_id=user["id"], username=user["username"])
