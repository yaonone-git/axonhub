#!/usr/bin/env bash
set -Eeuo pipefail

: "${FRP_SERVER_ADDR:?请设置 FRP_SERVER_ADDR}"
: "${FRP_TOKEN:?请设置 FRP_TOKEN}"
: "${AXONHUB_SERVER_PORT:?请设置 AXONHUB_SERVER_PORT}"

pids=()

cleanup() {
  if ((${#pids[@]} > 0)); then
    kill -TERM "${pids[@]}" 2>/dev/null || true
    wait || true
  fi
}

trap cleanup EXIT
trap 'exit 0' TERM INT

# 启动 AxonHub
"$@" &
pids+=("$!")

# 启动反向隧道
/usr/local/bin/frpc -c /etc/frp/frpc.toml &
pids+=("$!")

# 任一进程退出，就结束整个容器
wait -n "${pids[@]}" || true

echo "[entrypoint] AxonHub 或 frpc 已退出，结束容器。" >&2
exit 1
