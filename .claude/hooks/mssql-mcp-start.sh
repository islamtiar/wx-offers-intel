#!/bin/bash
# Registers the "mssql" MCP server (mcp-node-mssql) for this Claude Code
# session, so Claude can query the SQL Server / Azure SQL database directly.
#
# Credentials never live in this repo. They come from environment variables
# configured on the Claude Code environment itself (Environment settings ->
# Environment Variables), which this script just passes through to the MCP
# server process at session start.
#
# Required env vars (set these in the environment, not in code):
#   DB_HOST      e.g. yourserver.database.windows.net
#   DB_DATABASE  e.g. wx_offers
#   DB_USERNAME  SQL auth login
#   DB_PASSWORD  SQL auth password
#
# Optional (sane defaults for Azure SQL):
#   DB_PORT                      default 1433
#   DB_ENCRYPT                   default true   (Azure SQL requires TLS)
#   DB_TRUST_SERVER_CERTIFICATE  default false
set -euo pipefail

if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

if [ -z "${DB_HOST:-}" ] || [ -z "${DB_DATABASE:-}" ] || [ -z "${DB_USERNAME:-}" ] || [ -z "${DB_PASSWORD:-}" ]; then
  echo "[mssql-mcp] Skipping registration: set DB_HOST, DB_DATABASE, DB_USERNAME, DB_PASSWORD as environment variables on this Claude Code environment to enable the SQL Server MCP connection." >&2
  exit 0
fi

DB_PORT="${DB_PORT:-1433}"
DB_ENCRYPT="${DB_ENCRYPT:-true}"
DB_TRUST_SERVER_CERTIFICATE="${DB_TRUST_SERVER_CERTIFICATE:-false}"

claude mcp remove mssql --scope local >/dev/null 2>&1 || true

claude mcp add mssql --scope local \
  -e DB_HOST="$DB_HOST" \
  -e DB_PORT="$DB_PORT" \
  -e DB_USERNAME="$DB_USERNAME" \
  -e DB_PASSWORD="$DB_PASSWORD" \
  -e DB_DATABASE="$DB_DATABASE" \
  -e DB_ENCRYPT="$DB_ENCRYPT" \
  -e DB_TRUST_SERVER_CERTIFICATE="$DB_TRUST_SERVER_CERTIFICATE" \
  -- npx -y mcp-node-mssql >/dev/null

echo "[mssql-mcp] Registered mssql MCP server (host=$DB_HOST db=$DB_DATABASE)."
