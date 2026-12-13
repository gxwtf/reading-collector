#!/bin/bash
# nginx-vhost-audit.sh — 检查所有 443 vhost 是否符合《广学五题坊建站标准》
#
# 用法：scripts/nginx-vhost-audit.sh          # 只报告不合规
#       scripts/nginx-vhost-audit.sh -v       # 连合规的一起列出
#
# 判定项（缺一即不合规）：
#   1. listen 127.0.0.1:8143 ssl proxy_protocol;   —— frp 回源入口
#   2. include /etc/nginx/conf.d/edge-server.inc;  —— 爬虫/扫描/robots
#   3. 反代站必须带 X-Real-IP $remote_addr、X-Forwarded-For $remote_addr
#      （XFF 禁止用 $proxy_add_x_forwarded_for，否则可被伪造）
#
# 只读 /etc/nginx 下的生效配置（sites-enabled + conf.d），不需要 sudo
# （nginx -T 不在免密白名单，故不用它）。
set -u
VERBOSE=0
[ "${1:-}" = "-v" ] && VERBOSE=1

TMPPY=$(mktemp /tmp/nginx-audit-XXXXXX.py)
trap 'rm -f "$TMPPY"' EXIT

cat > "$TMPPY" <<'PYCODE'
import sys, re

text = sys.stdin.read()
blocks, depth, cur = [], 0, None
for line in text.splitlines():
    if line.strip().startswith("server {"):
        cur = []; depth = 1; continue
    if cur is not None:
        cur.append(line)
        depth += line.count("{") - line.count("}")
        if depth <= 0:
            blocks.append("\n".join(cur)); cur = None

verbose = sys.argv[1] == "1"
rows = []
for b in blocks:
    if "443" not in b and "8143" not in b:
        continue
    m = re.search(r"server_name\s+([^;]+);", b)
    name = m.group(1).strip() if m else "-"
    issues = []
    if "127.0.0.1:8143" not in b:
        issues.append("缺 8143 监听")
    if "edge-server.inc" not in b:
        issues.append("缺 edge-server.inc")
    if "proxy_pass" in b and "acme-challenge" not in b:
        xff = re.findall(r"proxy_set_header\s+X-Forwarded-For\s+([^;]+);", b)
        if not xff:
            issues.append("缺 X-Forwarded-For")
        elif any("proxy_add_x_forwarded_for" in x for x in xff):
            issues.append("XFF 可伪造")
        if not re.search(r"proxy_set_header\s+X-Real-IP", b):
            issues.append("缺 X-Real-IP")
    rows.append((name, issues))

bad = [r for r in rows if r[1]]
for name, issues in rows:
    mark = "✗" if issues else "✓"
    if issues or verbose:
        detail = "、".join(issues) if issues else "OK"
        print(f"{mark} {name:<28} {detail}")
print(f"\n共 {len(rows)} 个 443 vhost，不合规 {len(bad)} 个")
sys.exit(1 if bad else 0)
PYCODE

cat /etc/nginx/sites-enabled/* /etc/nginx/conf.d/*.conf 2>/dev/null | python3 "$TMPPY" "$VERBOSE"
