"""운영 DB 읽기 전용 조회 — SQL 을 표준 입력으로 받아 표로 찍는다.

    python tool/ro_query.py < query.sql        (또는 heredoc)

계정 `analytics_ro` 는 스키마 `analytics` 의 뷰만 읽는다(docs/_sql_20261223_analytics_readonly_role.sql).
비밀번호는 사용자 환경변수 BUGCHAMP_RO_PW 에만 있다 — 이 파일·저장소에 적지 않는다.
"""

import os
import sys
import winreg

import psycopg


def _password() -> str:
    pw = os.environ.get("BUGCHAMP_RO_PW")
    if pw:
        return pw
    # 환경변수를 넣은 뒤 셸을 다시 켜지 않았으면 프로세스에는 아직 없다.
    with winreg.OpenKey(winreg.HKEY_CURRENT_USER, "Environment") as k:
        return winreg.QueryValueEx(k, "BUGCHAMP_RO_PW")[0]


def main() -> None:
    sys.stdout.reconfigure(encoding="utf-8")
    sql = sys.stdin.buffer.read().decode("utf-8")
    with psycopg.connect(
        host="aws-0-ap-southeast-1.pooler.supabase.com",
        port=5432,
        dbname="postgres",
        user="analytics_ro.rvmpwyycivmtrbbynjyy",
        password=_password(),
        sslmode="require",
        connect_timeout=15,
    ) as conn:
        cur = conn.execute(sql)
        print(" | ".join(d.name for d in cur.description))
        for row in cur:
            print(" | ".join("" if v is None else str(v) for v in row))


if __name__ == "__main__":
    main()
