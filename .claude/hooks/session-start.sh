#!/bin/bash
set -euo pipefail

if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

cd "$CLAUDE_PROJECT_DIR"

if [ -f "package-lock.json" ] || [ -f "package.json" ]; then
  echo "Installing npm dependencies..."
  npm install --no-audit --no-fund
fi

if [ -f "yarn.lock" ]; then
  echo "Installing yarn dependencies..."
  yarn install --frozen-lockfile || yarn install
fi

if [ -f "pnpm-lock.yaml" ]; then
  echo "Installing pnpm dependencies..."
  pnpm install
fi

if [ -f "pyproject.toml" ]; then
  if grep -q "\[tool.poetry\]" pyproject.toml 2>/dev/null; then
    echo "Installing Poetry dependencies..."
    poetry install --no-interaction
  else
    echo "Installing project via pip..."
    pip install -e . || pip install .
  fi
fi

if [ -f "requirements.txt" ]; then
  echo "Installing pip requirements..."
  pip install -r requirements.txt
fi

if [ -f "requirements-dev.txt" ]; then
  echo "Installing pip dev requirements..."
  pip install -r requirements-dev.txt
fi

if [ -f "Pipfile" ]; then
  echo "Installing Pipenv dependencies..."
  pipenv install --dev --deploy || pipenv install --dev
fi

if [ -f "Gemfile" ]; then
  echo "Installing Bundler dependencies..."
  bundle install
fi

if [ -f "Cargo.toml" ]; then
  echo "Fetching cargo dependencies..."
  cargo fetch
fi

if [ -f "go.mod" ]; then
  echo "Downloading go modules..."
  go mod download
fi

echo "Session start hook complete."
