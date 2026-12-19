#!/bin/bash
# reading 项目级部署冒烟：由 ~/gxdeploy/scripts/deploy.sh 按约定调用
# 环境变量（部署器注入）：APP_URL、RESOLVE_IP
set -uo pipefail

base="${APP_URL:?缺少 APP_URL}"
resolve_ip="${RESOLVE_IP:-39.105.54.184}"
curl_opts=()
case "$base" in
  *://127.0.0.1*|*://localhost*) ;;
  *) host="$(printf '%s' "$base" | sed -E 's#https?://##; s#/.*##')"; curl_opts=(--resolve "$host:443:$resolve_ip") ;;
esac

fails=0
check() { # name expected path [grep]
  local name="$1" want="$2" path="$3" needle="${4:-}"
  local body code
  body=$(curl -sSL --max-time 25 "${curl_opts[@]}" -w '\n%{http_code}' "$base$path" 2>/dev/null || true)
  code=$(printf '%s' "$body" | tail -n1)
  if [ "$code" != "$want" ]; then
    printf '  ✗ %-34s %s（期望 %s）\n' "$name" "$code" "$want"
    fails=$((fails+1)); return
  fi
  if [ -n "$needle" ] && ! printf '%s' "$body" | head -n -1 | grep -q "$needle"; then
    printf '  ✗ %-34s 缺少关键字 %s\n' "$name" "$needle"
    fails=$((fails+1)); return
  fi
  printf '  ✓ %-34s %s\n' "$name" "$code"
}

check "健康检查" 200 "/api/health"
check "登录页" 200 "/login" "登录"
check "批注页（未登录跳转）" 200 "/annotations"
check "未登录访问分享页" 404 "/s/__nope__"

# 静态资源抽样：从登录页 HTML 里取一个 chunk
chunk=$(curl -sSL --max-time 25 "${curl_opts[@]}" "$base/login" 2>/dev/null \
  | grep -oE '/_next/static/chunks/[^"]+\.js' | head -1 || true)
if [ -n "$chunk" ]; then
  check "静态分片 ${chunk##*/}" 200 "$chunk"
else
  printf '  ! 未能从 /login 取到 chunk，跳过静态分片检查\n'
fi

if [ "$fails" -gt 0 ]; then
  printf '— 项目级冒烟失败：%d 项 —\n' "$fails"
  exit 1
fi
printf '— 项目级冒烟通过 —\n'
