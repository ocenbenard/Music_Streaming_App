# Copilot / AI agent instructions for this repository

Purpose: quick, actionable guidance for AI coding agents working on this Streamlit music/video app.

**Big Picture**
- **Entry point:** `app.py` is a Streamlit app (UI + orchestration). Agents should treat this as the primary runtime file.
- **Persistence:** a local SQLite DB at `database.db` accessed via `utils/db.py`. Migrations live in `migrations/`.
- **Auth:** password hashing and user management are in `utils/auth.py` (uses `passlib.hash.bcrypt`).
- **Media storage:** S3 integration lives in `utils/s3.py` (uses `boto3`). Uploaded files may be stored locally under `uploads/` or in S3.
- **Deployment:** `Procfile` + `setup.sh` are prepared for Heroku-like deployments; `setup.sh` creates `.streamlit/config.toml` and configures Streamlit server options.

**Key files to inspect before making changes**
- `app.py` — streamlit UI and calls into `utils/`.
- `utils/auth.py` — `create_user(username, password)` and `authenticate(username, password)` show the project's auth pattern.
- `utils/db.py` — `get_db()` and `init_db()` show DB location and migration loading.
- `migrations/init_db.sgl` — schema for `users` and `media` tables (note extension; see Gotchas).
- `utils/s3.py` — `upload_to_s3(file_bytes, filename)` and `generate_presigned_url(key)`: S3 API usage and expected environment variables.

**Local developer workflows (explicit commands & examples)**
- Create virtualenv and install deps:
  - `python -m venv .venv`
  - Windows PowerShell: `.\.venv\Scripts\Activate.ps1`
  - `pip install -r requirements.txt`
- Initialize the DB (run once):
  - `python -c "from utils.db import init_db; init_db()"`
- Quick create a test user (example):
  - `python -c "from utils.db import init_db; from utils.auth import create_user; init_db(); create_user('alice','password')"`
- Run locally:
  - `streamlit run app.py`
- Heroku / production (Procfile): `web: sh setup.sh && streamlit run app.py --server.port $PORT`

**Environment / Integration points**
- The app expects environment variables (used in `utils/s3.py` and `setup.sh`):
  - `S3_BUCKET`
  - `AWS_ACCESS_KEY_ID`
  - `AWS_SECRET_ACCESS_KEY`
  - `AWS_REGION` (defaults to `us-east-1`)
  - `PORT` (used by `setup.sh`/Procfile)
- `python-dotenv` is present and `utils/s3.py` calls `load_dotenv()` — agents can load a local `.env` in dev, but never commit secrets.

**Project-specific conventions & patterns**
- Utility modules live under `utils/` and export small, focused functions (e.g. `create_user`, `upload_to_s3`). Prefer adding helpers there.
- DB usage is manual SQL with `?` placeholders (SQLite). Follow the same pattern and ensure `conn.commit()` + `conn.close()`.
- Passwords are hashed with `passlib.hash.bcrypt` — do not replace with plaintext or a different scheme without a migration plan.
- S3 helpers expect raw bytes and return an S3 key (string) or `None` on credentials errors.

**Discoverable gotchas / important notes**
- File name mismatch: `utils/db.py` expects `migrations/init_db.sql` (variable `SQL_PATH`), but the repo contains `migrations/init_db.sgl`. Agents should handle both names when running or updating migrations.
- There are no tests or CI config in the repo — manual verification by running the app is the default.
- `database.db` is in project root (created by `utils/db.py`). Be careful when changing DB paths.

**Editing & PR guidance for agents**
- Make minimal, well-scoped changes. Update the smallest number of files needed.
- Run the app locally after edits (use the commands above) to sanity-check behavior.
- Never add secrets to the repo. If you need to document or test secrets, use placeholders and document required env variables.
- When changing DB schema, update `migrations/init_db.sgl` (or `init_db.sql`) and provide a migration or clear instructions for existing installs.

If anything above is unclear or you want more examples (e.g., small refactor templates or suggested tests), tell me which area to expand.
