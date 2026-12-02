#!/usr/bin/env bash
# One-time setup for GitHub Codespaces / dev containers.
set -euo pipefail

npm install

if [ ! -f .env ]; then
  cp .env.example .env
  secret=$(node -e "console.log(require('crypto').randomBytes(32).toString('hex'))")
  sed -i "s|^NEXTAUTH_SECRET=.*|NEXTAUTH_SECRET=\"${secret}\"|" .env
  # In a codespace the app is reached through a forwarded https URL, not localhost.
  if [ -n "${CODESPACE_NAME:-}" ] && [ -n "${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN:-}" ]; then
    url="https://${CODESPACE_NAME}-3000.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN}"
    sed -i "s|^NEXTAUTH_URL=.*|NEXTAUTH_URL=\"${url}\"|" .env
  fi
fi

# Create the SQLite database and generate the Prisma client.
npx prisma db push
