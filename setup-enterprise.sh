#!/usr/bin/env bash
set -euo pipefail

# ----------------- 0. Watch mode -----------------
WATCH_MODE=false
if [ "${1:-}" == "--watch" ]; then
  WATCH_MODE=true
  echo "🔹 Watch mode enabled: MFEs and shell will rebuild on changes."
fi
if [ "${1:-}" == "create-mfe" ]; then
  create_mfe "$2"
  exit 0
fi

echo "➡ Starting enterprise monorepo setup..."

# ----------------- 1. Fix permissions -----------------
sudo chown -R node:node /workspaces/enterprise-mf-monorepo || true

# ----------------- 2. Setup PNPM -----------------
mkdir -p /workspaces/enterprise-mf-monorepo/.pnpm-bin
corepack prepare pnpm@latest --activate || true
export PATH="/workspaces/enterprise-mf-monorepo/.pnpm-bin:$PATH"
if ! grep -q ".pnpm-bin" ~/.bashrc; then
  echo 'export PATH="/workspaces/enterprise-mf-monorepo/.pnpm-bin:$PATH"' >> ~/.bashrc
fi

# ----------------- 3. Install missing root dependencies -----------------
CORE_DEPS=("react" "react-dom" "@mui/material" "zustand" "@emotion/react" "@emotion/styled" "react-router-dom")
MISSING_DEPS=()
for dep in "${CORE_DEPS[@]}"; do
  if ! pnpm list -w --depth 0 | grep -q "$dep"; then
    MISSING_DEPS+=("$dep")
  fi
done
if [ ${#MISSING_DEPS[@]} -ne 0 ]; then
  echo "🔹 Installing missing root dependencies: ${MISSING_DEPS[*]}"
  pnpm add -w "${MISSING_DEPS[@]}"
fi

# ----------------- 4. Install all workspace dependencies -----------------
echo "🔹 Installing all workspace dependencies..."
pnpm install

# ----------------- 5. Detect MFEs -----------------
if command -v yq &> /dev/null; then
  MFE_DIRS=($(yq eval '.packages[]' pnpm-workspace.yaml | grep -E '^apps/' || true))
else
  echo "⚠️ yq not found. Using filesystem scan for MFEs."
  MFE_DIRS=($(find apps -maxdepth 1 -mindepth 1 -type d))
fi
echo "🔹 Detected MFEs: ${MFE_DIRS[*]}"

# ----------------- 6. Ensure MFEs export App if missing -----------------
for mfe in "${MFE_DIRS[@]}"; do
  INDEX_FILE="$mfe/src/index.ts"
  APP_FILE="$mfe/src/App.tsx"
  if [ -f "$APP_FILE" ] && [ ! -f "$INDEX_FILE" ]; then
    echo "🔹 Creating index.ts for $mfe"
    echo "export { default as App } from './App';" > "$INDEX_FILE"
  fi
done

# ----------------- 7. Detect changed packages -----------------
echo "🔹 Detecting changed packages..."
CHANGED_PACKAGES=()
CHANGED_FILES=$(git diff --name-only HEAD~1 || true)

for pkg in "${MFE_DIRS[@]}" "packages/ui-kit"; do
  for file in $CHANGED_FILES; do
    if [[ $file == $pkg/* ]]; then
      CHANGED_PACKAGES+=("$pkg")
      break
    fi
  done
done

# Remove duplicates
CHANGED_PACKAGES=($(echo "${CHANGED_PACKAGES[@]}" | tr ' ' '\n' | sort -u))

if [ ${#CHANGED_PACKAGES[@]} -eq 0 ]; then
  echo "No packages changed. Skipping rebuild."
else
  echo "Packages to rebuild: ${CHANGED_PACKAGES[*]}"
  for pkg in "${CHANGED_PACKAGES[@]}"; do
    BASE_NAME=$(basename "$pkg")
    echo "🔹 Building $BASE_NAME..."
    pnpm --filter "$BASE_NAME" run build
  done
fi

# ----------------- 8. Kill previous processes -----------------
echo "🔹 Cleaning previous running shell/MFE processes..."
PIDS=$(lsof -iTCP -sTCP:LISTEN -t | xargs)
if [ -n "$PIDS" ]; then
  echo "  Killing processes: $PIDS"
  kill -9 $PIDS || true
fi

# ----------------- 9. Prepare logs directory -----------------
mkdir -p logs

# ----------------- 10. Start shell + MFEs -----------------
echo "🔹 Starting shell + MFEs..."
SHELL_PORT=3000
MFE_START_PORT=3001

is_port_free() { ! lsof -iTCP:$1 -sTCP:LISTEN -t >/dev/null; }

start_service() {
  local name=$1
  local cmd=$2
  local port=$3
  local log_file=$4
  while ! is_port_free $port; do
    port=$((port + 1))
  done
  if $WATCH_MODE; then
    echo "  Starting $name on port $port (watch mode) → $log_file"
    PORT=$port $cmd --watch > "$log_file" 2>&1 &
  else
    echo "  Starting $name on port $port → $log_file"
    PORT=$port $cmd > "$log_file" 2>&1 &
  fi
  echo $port
}

SHELL_CMD="pnpm --filter shell start"
SHELL_PORT=$(start_service "shell" "$SHELL_CMD" $SHELL_PORT "logs/shell.log")

for mfe in "${MFE_DIRS[@]}"; do
  MFE_NAME=$(basename "$mfe")
  MFE_CMD="pnpm --filter $MFE_NAME start"
  PORT=$MFE_START_PORT
  PORT=$(start_service "$MFE_NAME" "$MFE_CMD" $PORT "logs/$MFE_NAME.log")
  MFE_START_PORT=$((PORT + 1))
done

sleep 5

# ----------------- 11. Print URLs -----------------
echo "🔹 Running services URLs (logs in logs/<service>.log):"
echo "Shell: http://localhost:$SHELL_PORT (logs/shell.log)"
for i in "${!MFE_DIRS[@]}"; do
  MFE_NAME=$(basename "${MFE_DIRS[$i]}")
  PORT=$((MFE_START_PORT - ${#MFE_DIRS[@]} + i))
  echo "$MFE_NAME: http://localhost:$PORT (logs/$MFE_NAME.log)"
done

# ----------------- 12. Troubleshooting -----------------
cat <<'EOF'

🚑 Troubleshooting:
 - If you see EACCES errors with pnpm store:
     sudo chown -R node:node /workspaces/enterprise-mf-monorepo
     pnpm store prune

 - To rebuild everything:
     pnpm install --force
     pnpm --filter @company/ui-kit run build
     pnpm --filter <each-MFE> run build
     pnpm --filter shell run build

 - To run tests:
     pnpm test

 - To scaffold a new MFE:
     ./scripts/new-mfe.sh mfe-name

 - Logs are stored in logs/<service>.log for independent debugging.

EOF

echo "✅ Enterprise monorepo setup and start complete!"

# ----------------- 13. Create new MFE -----------------
create_mfe() {
  local mfe_name=$1
  if [ -z "$mfe_name" ]; then
    echo "❌ Please provide a MFE name: ./setup-enterprise.sh create-mfe <name>"
    exit 1
  fi

  local mfe_path="apps/$mfe_name"
  if [ -d "$mfe_path" ]; then
    echo "❌ MFE $mfe_name already exists at $mfe_path"
    exit 1
  fi

  echo "🔹 Creating new MFE: $mfe_name at $mfe_path"

  # Copy template
  cp -r scripts/mfe-template "$mfe_path"

  # Replace placeholder name in package.json & webpack.config.js
  sed -i "s/mfe_template/$mfe_name/g" "$mfe_path/package.json"
  sed -i "s/mfe_template/$mfe_name/g" "$mfe_path/webpack.config.js"

  echo "✅ MFE $mfe_name created successfully! Run './setup-enterprise.sh' to build and start."
}