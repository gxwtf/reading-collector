# 交接：阅读收集（reading-collector）· 2026-11-07

给接手这个项目的远程 agent / 下一个会话。上游对话已完成一轮大改，这里是当前真实状态。

## 一句话

`reading-collector` 已经是**可用的云端阅读库**：贴链接/订阅 RSS/导入 Markdown → 抓正文或转写音视频 → AI 概括 → 划线批注 → 分享（短链/微信码/金句图）。线上 <https://reading.gxwtf.cn>。

## 运行事实

| 项 | 值 |
| --- | --- |
| 服务器 | `ssh gx`（39.105.54.184:6000，gxwtf，已配密钥免密；sudo 部分免密） |
| 目录 | `~/gxwtf_reading`（Next 16 + Prisma 7 + Python worker） |
| 服务 | `gxreading`（3005）、`gxreading-worker`；`sudo -n systemctl restart gxreading` |
| 库 | PostgreSQL `gxwtf_reading`；迁移在 `prisma/migrations`（含 `add_trgm_indexes`、`add_share_token`） |
| 仓库 | `gxwtf/reading-collector`（主）+ `kyoukawa/reading-collector`（镜像） |
| 文档 | `docs/wiki/*`，发布在 `dev.gxwtf.cn/reading/` |

## 当前状态（2026-12-02）

- **书库功能已整体移除**（2026-11-28，`5788573`）：页面/API/worker/schema/`~/reading-books` 全删，`gxreading-dav` 已停（inactive 属预期）；`/books`、`/readest-setup`、`/api/books/*`、`/api/v1/books` 均 404；备份在 `~/backups/reading-library-20261128-114323/`
- 阅读器改由 **BookOrbit**（`book.gxwtf.cn`，`bookorbit-app` 容器 healthy）独立承担，OIDC 走本站 `/oidc`；Readest / Calibre-Web 弃用，`gxreadest.service` 停用（failed 属预期）
- **PDF 原样查看**（2026-11-28，`5cf7213`/`7a0734d`）：`kind=document` 且带 `pdfPath` 的条目在详情页用 `<object type="application/pdf">` 指向本站代理 `/api/pdf/<id>`（未登录 401、越权 404）；本地 PDF 可直接拖进投放区，文件落在 `~/reading-pdfs/<sha256>.pdf`；抽取文字仍保留可搜索/划线
- 内容侧复核（2026-11-30）：`Entry` 33 条、`Highlight` 2 条、PDF 条目 1 条（id 70）；`pnpm typecheck` 通过；`~/reading-pdfs/` 1 个 PDF，`~/reading-books/` 仅剩空目录 `u2691`（书库已移除，`worker/sync_library.sh` 随之删除，无需再跑一致性检查）；`/` 与 `/annotations` 307（登录跳转）、`/books` 404 符合预期
- 会话与部署小修（2026-11-29）：`src/lib/iron.ts` 的 iron-session `ttl` 改为 24 小时（`e6a781e`）；统一部署器（现位于 `~/gxdeploy/scripts/deploy.sh`）只在存在 prisma schema 时才跑 `prisma generate`，纯 MySQL 项目（gxreact 等）不再误判失败（`617a50a`）
- 前端验证改走 e2e 脚本（`scripts/e2e/`，Edge + playwright-core，10 项断言），不再依赖服务器装 Playwright
- 账号隔离已落地：笔记/条目按广学账号隔离 DB/API/页面
- 元数据统一走 **ISBN 匹配**（豆瓣 `/isbn/` 直达），`gx-bookmeta.service` 每 6 小时补全一次
- ⚠️ 待处理（2026-12-01 体检发现，12-02 仍在刷）：`gx-bookmeta.timer` 仍每 6 小时触发，但 `worker/enrich_isbn.py` 已随书库移除（`5788573`）被删，服务每次都 `status=2` 失败刷日志（近 2 天 9 次）；该脚本原本补全的是 Book 表元数据，书库已迁到 BookOrbit，建议停用 `gx-bookmeta.timer`（需 sudo，未擅自操作）
- 内容侧复核（2026-12-03）：`pnpm typecheck` 通过；`~/reading-pdfs/` 1 个 PDF；`/tmp` 无 gxwtf 名下超 1 天文件（其余为他人 socket/临时目录，未动），仓库无未跟踪 `.tmp/.bak`；书库一致性检查已随书库移除作废（`worker/sync_library.sh` 不存在，属预期）；`gx-bookmeta.timer` 仍在每 6 小时失败刷日志（最近 12-02 22:34，`worker/enrich_isbn.py` 不存在），仍待停用
- 内容侧复核（2026-12-04）：`pnpm typecheck` 通过；DB `Entry` 33 条、`Highlight` 2 条（与 11-30 持平）；`~/reading-pdfs/` 1 个 PDF；`/tmp` 清掉 gxwtf 名下唯一超 1 天文件 `/tmp/.ses`（12-01 遗留），仓库无未跟踪 `.tmp/.bak`；书库一致性检查仍作废（`worker/sync_library.sh` 不存在，属预期）；`gx-bookmeta.timer` 仍在每 6 小时失败刷日志（最近 12-03 22:34），仍待停用
- 内容侧复核（2026-12-05）：`pnpm typecheck` 通过；DB `Entry` 33 条、`Highlight` 2 条、PDF 条目 1 条，`~/reading-pdfs/` 1 个 PDF（四者吻合）；`/tmp` 无 gxwtf 名下超 1 天文件，仓库无未跟踪 `.tmp/.bak`；顺手修掉 `deploy/dream.sh` 里过期的书库采集（`Book` 表已删，改查 PDF 条目数）与「跑 `worker/sync_library.sh`」的作废指令；`gx-bookmeta.timer` 仍在每 6 小时失败刷日志，仍待停用
- 内容侧复核（2026-12-06）：`pnpm typecheck` 通过；DB `Entry` 33 条、`Highlight` 2 条、PDF 条目 1 条，`~/reading-pdfs/` 1 个 PDF（吻合）；`/tmp` 清掉 gxwtf 名下 12-03 及更早的遗留（tsx 缓存、截图/日志、Edge 临时目录等约 40 项，保留仍在用的 `/tmp/pymp-wqipj2t6` 套接字），仓库无未跟踪 `.tmp/.bak`；书库一致性检查仍作废（`worker/sync_library.sh` 不存在，属预期）；`gx-bookmeta.timer` 仍在每 6 小时失败刷日志（最近 12-05 22:34），仍待停用
- 内容侧复核（2026-12-07）：`pnpm typecheck` 通过；DB `Entry` 33 条、`Highlight` 2 条、PDF 条目 1 条，`~/reading-pdfs/` 1 个 PDF（吻合）；`/tmp` 清掉 gxwtf 名下 12-04 及更早的遗留（`import-enhance/` 截图、若干构建/调试日志、已无进程占用的 `pymp-wqipj2t6` 套接字目录），仓库无未跟踪 `.tmp/.bak`；书库一致性检查仍作废（`worker/sync_library.sh` 不存在，属预期）；`gx-bookmeta.timer` 仍在每 6 小时失败刷日志（最近 12-06 22:34），仍待停用
- 内容侧复核（2026-12-08）：`pnpm typecheck` 通过；DB `Entry` 33 条、`Highlight` 2 条、PDF 条目 1 条，`~/reading-pdfs/` 1 个 PDF（吻合）；`/tmp` 清掉 gxwtf 名下唯一超 1 天文件 `/tmp/ai-sdsz-before-test.db`（6-10 遗留，无进程占用），仓库无未跟踪 `.tmp/.bak`；服务 `gxreading`/`gxreading-worker`/`nginx` active，`gxreading-dav`/`gxreadest` inactive（属预期）；磁盘 79%（390G 可用）；`gx-bookmeta.timer` 仍在每 6 小时失败刷日志（最近 12-07 22:34），仍待停用
- 内容侧复核（2026-12-09）：`pnpm typecheck` 通过；DB `Entry` 33 条、`Highlight` 2 条、PDF 条目 1 条，`~/reading-pdfs/` 1 个 PDF（吻合）；`/tmp` 清掉 gxwtf 名下 12-06 遗留 4 项（`dsh-workspace-changes-kH0Mbx/`、`gxwtf-wp-cron.lock`、`.tk`、`.r`，均无进程占用），仓库无未跟踪 `.tmp/.bak`；发现 `~/dream/dream.sh`（实际执行的那份）仍是 11-08 旧版、还在让 agent 跑已不存在的 `worker/sync_library.sh`，已用仓库 `deploy/dream.sh` 覆盖同步（旧版备份 `dream.sh.bak-20261209`）；`gx-bookmeta.timer` 仍在每 6 小时失败刷日志（最近 12-08 22:34），仍待停用
- 内容侧复核（2026-12-10）：`pnpm typecheck` 通过；DB `Entry` 33 条、`Highlight` 2 条、PDF 条目 1 条，`~/reading-pdfs/` 1 个 PDF（吻合）；`/tmp` 无 gxwtf 名下超 1 天文件，仓库无未跟踪 `.tmp/.bak`；修掉 `deploy/dream.sh` 里查已删表 `BookAnnotation` 的笔记统计（改查 `Highlight`，此前每日派单里笔记数一直是 `?`）；`gx-bookmeta.timer` 仍在每 6 小时失败刷日志（最近 12-09 22:34），仍待停用
- 内容侧复核（2026-12-11）：`pnpm typecheck` 通过；DB `Entry` 33 条、`Highlight` 2 条、PDF 条目 1 条，`~/reading-pdfs/` 1 个 PDF（吻合）；`/tmp` 清掉 gxwtf 名下 12-09 遗留 2 项（`old_cn.py`、空的 `gxwtf-wp-cron.lock`），保留仍被 python 进程占用的 `/tmp/pymp-855_1n3j` 套接字；仓库无未跟踪 `.tmp/.bak`；磁盘 79%（386G 可用）；`gx-bookmeta.timer` 仍在每 6 小时失败刷日志（最近 12-10 22:35），仍待停用
- 内容侧复核（2026-12-12）：`pnpm typecheck` 通过；DB `Entry` 33 条、`Highlight` 2 条、PDF 条目 1 条，`~/reading-pdfs/` 1 个 PDF（吻合）；`/tmp` 无 gxwtf 名下超 1 天文件，仓库无未跟踪 `.tmp/.bak`；磁盘 78%（401G 可用）；`gx-bookmeta.timer` 仍在每 6 小时失败刷日志（最近 12-11 18:32，`worker/enrich_isbn.py` 不存在），已连续 12 天，仍待停用
- 内容侧复核（2026-12-13）：`pnpm typecheck` 通过；DB `Entry` 33 条、`Highlight` 2 条、PDF 条目 1 条，`~/reading-pdfs/` 1 个 PDF（吻合）；`/tmp` 无 gxwtf 名下超 1 天文件，仓库无未跟踪 `.tmp/.bak`；磁盘 79%（390G 可用）；英文名统一为 **Guangxue Reading**（`90678e5`，仅 README 标题，无功能变更）；`gx-bookmeta.timer` 仍在每 6 小时失败刷日志（最近 12-12 18:32，`worker/enrich_isbn.py` 不存在），已连续 13 天，仍待停用
- 内容侧复核（2026-12-14）：`pnpm typecheck` 通过；DB `Entry` 33 条、`Highlight` 2 条、PDF 条目 1 条（id 70 → `~/reading-pdfs/bdfaa68d8984f0dc02beaca527b76f20.pdf`），`~/reading-pdfs/` 1 个 PDF（吻合）；`/tmp` 无 gxwtf 名下超 1 天文件，仓库无未跟踪 `.tmp/.bak`；磁盘 79%（379G 可用）；跑了一遍 12-13 新增的 `~/gxdeploy/scripts/nginx-vhost-audit.sh`（当时在 reading 仓库）：35 个 443 vhost 中仅 `volleyball.gxwtf.cn` 不合规（X-Forwarded-For 可伪造，需改 nginx，未擅动）；`gx-bookmeta.timer` 仍在每 6 小时失败刷日志（最近 12-13 18:32，`worker/enrich_isbn.py` 不存在），已连续 14 天，仍待停用
- 内容侧复核（2026-12-15）：`pnpm typecheck` 通过；DB `Entry` 33 条、`Highlight` 2 条、PDF 条目 1 条，`~/reading-pdfs/` 1 个 PDF（吻合）；`/tmp` 清掉 gxwtf 名下 12-12 遗留 3 项（`com.microsoft.Edge.1PUJLz/`、`dsh-spill-HoqnBM/`、`dsh-subprocess-0KrfC7/`，均无进程占用），仓库无未跟踪 `.tmp/.bak`；磁盘 80%（370G 可用）；`gx-bookmeta.timer` 仍在每 6 小时失败刷日志（最近 12-14 18:32，`worker/enrich_isbn.py` 不存在），已连续 15 天，仍待停用
- 内容侧复核（2026-12-16）：`pnpm typecheck` 通过；DB `Entry` 33 条、`Highlight` 2 条、PDF 条目 1 条，`~/reading-pdfs/` 1 个 PDF（吻合）；`/tmp` 无 gxwtf 名下超 1 天文件，仓库无未跟踪 `.tmp/.bak`；服务 `gxreading`/`gxreading-worker`/`nginx` active，`gxreading-dav`/`gxreadest` inactive（属预期）；磁盘 80%（357G 可用）；`gx-bookmeta.timer` 仍在每 6 小时失败刷日志（最近 12-15 18:32，`worker/enrich_isbn.py` 不存在），已连续 16 天，仍待停用
- 内容侧复核（2026-12-17）：`pnpm typecheck` 通过；DB `Entry` 33 条、`Highlight` 2 条、PDF 条目 1 条（id 70 → `~/reading-pdfs/bdfaa68d8984f0dc02beaca527b76f20.pdf`），`~/reading-pdfs/` 1 个 PDF（吻合）；`/tmp` 无 gxwtf 名下超 1 天文件，仓库无未跟踪 `.tmp/.bak`；服务 `gxreading`/`gxreading-worker`/`nginx` active，`gxreading-dav`/`gxreadest` inactive（属预期）；⚠️ 磁盘一天内从 80%（357G 可用）涨到 **89%（207G 可用）**，非本站产生（本站内容无变化），需老大排查；`gx-bookmeta.timer` 仍在每 6 小时失败刷日志（最近 12-16 22:34，`worker/enrich_isbn.py` 不存在），已连续 17 天，仍待停用
- 内容侧复核（2026-12-18）：`pnpm typecheck` 通过；DB `Entry` 33 条、`Highlight` 2 条、PDF 条目 1 条（id 70 → `~/reading-pdfs/bdfaa68d8984f0dc02beaca527b76f20.pdf`），`~/reading-pdfs/` 1 个 PDF（吻合）；`/tmp` 无 gxwtf 名下超 1 天文件，仓库无未跟踪 `.tmp/.bak`；服务 `gxreading`/`gxreading-worker`/`nginx` active，`gxreading-dav`/`gxreadest` inactive（属预期），12-17 17:15 有过一次重启后已恢复；⚠️ 磁盘继续恶化：95%（96G 可用），昨天 89%/207G，一天又少 111G，非本站产生，需老大排查；`gx-bookmeta.timer` 仍在每 6 小时失败刷日志（最近 12-17 23:15，`worker/enrich_isbn.py` 不存在），已连续 18 天，仍待停用
- 内容侧复核（2026-12-19）：`pnpm typecheck` 通过；DB `Entry` 33 条、`Highlight` 2 条、PDF 条目 1 条（id 70 → `~/reading-pdfs/bdfaa68d8984f0dc02beaca527b76f20.pdf`），`~/reading-pdfs/` 1 个 PDF（吻合）；`/tmp` 无 gxwtf 名下超 1 天文件（其余为他人 socket/临时目录，未动），无需清理，仓库无未跟踪 `.tmp/.bak`；服务 `gxreading`/`gxreading-worker`/`nginx` active，`gxreading-dav`/`gxreadest` inactive（属预期）；⚠️ 磁盘继续恶化：97%（67G 可用），昨天 95%/96G，一天又少 29G，非本站产生，需老大排查；`gx-bookmeta.timer` 仍在每 6 小时失败刷日志（最近 12-18 23:15，`worker/enrich_isbn.py` 不存在），已连续 19 天，仍待停用（需 sudo）
- 内容侧复核（2026-12-20）：`pnpm typecheck` 通过；DB `Entry` 33 条、`Highlight` 2 条、PDF 条目 1 条（id 70 → `~/reading-pdfs/bdfaa68d8984f0dc02beaca527b76f20.pdf`），`~/reading-pdfs/` 1 个 PDF（吻合）；`/tmp` 无 gxwtf 名下超 1 天文件，仓库无未跟踪 `.tmp/.bak`；服务 `gxreading`/`gxreading-worker`/`nginx` active，`gxreading-dav`/`gxreadest` inactive（属预期）；磁盘回落到 91%（170G 可用，昨 97%/67G，仍非本站产生，继续观察）；`gx-bookmeta.timer` 仍在每 6 小时失败刷日志（最近 12-19 23:15，`worker/enrich_isbn.py` 不存在），已连续 20 天，仍待停用（需 root 权限）
- 内容侧复核（2026-12-21）：`pnpm typecheck` 通过；DB `Entry` 33 条、`Highlight` 2 条、PDF 条目 1 条（id 70 → `~/reading-pdfs/bdfaa68d8984f0dc02beaca527b76f20.pdf`），`~/reading-pdfs/` 1 个 PDF（吻合）；`/tmp` 无 gxwtf 名下超 1 天文件（其余为他人 socket/临时文件，未动），仓库无未跟踪 `.tmp/.bak`；服务 `gxreading`/`gxreading-worker`/`nginx` active，`gxreading-dav`/`gxreadest` inactive（属预期）；磁盘 91%（164G 可用），与昨日 91%/170G 持平；`gx-bookmeta.timer` 仍 active 每 6 小时失败（最近 12-20 23:15，`worker/enrich_isbn.py` 不存在），已连续 21 天，仍待停用（需 root 权限）
- 内容侧复核（2026-12-22）：`pnpm typecheck` 通过；DB `Entry` 33 条、`Highlight` 2 条、PDF 条目 1 条（id 70 → `~/reading-pdfs/bdfaa68d8984f0dc02beaca527b76f20.pdf`），`~/reading-pdfs/` 1 个 PDF（吻合）；`/tmp` 唯一 gxwtf 名下超 1 天项 `/tmp/pymp-mqkf94xh` 是仍在 LISTEN 的 Python multiprocess 套接字（12-19 起），保留未删；仓库无未跟踪 `.tmp/.bak`；服务 `gxreading`/`gxreading-worker`/`nginx` active，`gxreading-dav`/`gxreadest` inactive（属预期），`/api/health` 200、`/books` 404；磁盘 91%（162G 可用，与昨日持平）；`gx-bookmeta.timer` 仍每 6 小时失败（最近 12-21 23:15，`worker/enrich_isbn.py` 不存在），已连续 22 天，仍待停用（需 root 权限）
- 内容侧复核（2026-12-23）：`pnpm typecheck` 通过；DB `Entry` 33 条、`Highlight` 2 条、PDF 条目 1 条（id 70 → `~/reading-pdfs/bdfaa68d8984f0dc02beaca527b76f20.pdf`），`~/reading-pdfs/` 1 个 PDF（吻合）；`/tmp` 无 gxwtf 名下超 1 天文件，仓库无未跟踪 `.tmp/.bak`；磁盘 92%（151G 可用，昨 91%/162G，仍非本站产生）；`gx-bookmeta.timer` 仍 active 每 6 小时失败（最近 12-22 23:15，`worker/enrich_isbn.py` 不存在），已连续 23 天，仍待停用（需 root 权限）
- 内容侧复核（2026-12-24）：`pnpm typecheck` 通过；DB `Entry` 33 条、`Highlight` 2 条、PDF 条目 1 条（id 70 → `~/reading-pdfs/bdfaa68d8984f0dc02beaca527b76f20.pdf`），`~/reading-pdfs/` 1 个 PDF（吻合）；仓库无未跟踪 `.tmp/.bak`；服务 `gxreading`/`gxreading-worker`/`nginx` active，`gxreading-dav`/`gxreadest` inactive（属预期），`/api/health` 200、`/books` 404；磁盘 93%（128G 可用，昨 92%/151G，仍非本站产生）；`gx-bookmeta.timer` 仍 active 每 6 小时失败（最近 12-23 23:15，`worker/enrich_isbn.py` 不存在），已连续 24 天，仍待停用（需 root 权限）
- 内容侧复核（2026-12-25）：`pnpm typecheck` 通过；DB `Entry` 33 条、`Highlight` 2 条、PDF 条目 1 条（id 70 → `~/reading-pdfs/bdfaa68d8984f0dc02beaca527b76f20.pdf`），`~/reading-pdfs/` 1 个 PDF（吻合）；`/tmp` 无 gxwtf 名下超 1 天文件，仓库无未跟踪 `.tmp/.bak`；服务 `gxreading`/`gxreading-worker`/`nginx` active，`gxreading-dav`/`gxreadest` inactive（属预期），`/api/health` 200、`/books` 404；磁盘 94%（121G 可用，昨 93%/128G，仍非本站产生）；`gx-bookmeta.timer` 仍 active 每 6 小时失败（最近 12-24 23:15，`worker/enrich_isbn.py` 不存在），已连续 25 天，仍待停用（需 root 权限）
- 服务：`gxreading`、`gxreading-worker`、`nginx` 均 active；`gxreading-dav`、`gxreadest` inactive（预期）
- 部署：零停机脚本 + `flock` 串行构建，保留旧 chunk；**禁止在仓库内裸跑 `pnpm build`**；2026-11-23 起统一部署器新增 `mode=static`（构建→快照→冒烟→失败回滚），并补登记 `gxmemorize`/`gxgis`/`gxis` 三个项目
- 账号隔离第一阶段已提交（`98f7058`，书库/笔记按广学账号隔离 DB/API/页面）
- 已提交（`2dfa1ba`）：EPUB 导入（`jszip` 解包 + `turndown` 转 Markdown，`/api/entries/epub` + `src/lib/{epub,entry-import}.ts`）、**OIDC Provider**（`src/app/oidc/*` + `src/lib/oidc.ts`，签名私钥在 `.oidc/`，已加 `.gitignore`）；Markdown 导入已抽到 `saveTextEntry` 复用；`worker/prune_stale_books.py` 与 `readest.ts` 跳过 `Readest/`、`covers/` 目录的小修一并入库
- 阅读体验（2026-11-27/28）：排版设置面板（字体/字号/行距/段距/版心）、搜索命中高亮 + 正文目录、附件图片上传；修掉公众号正文不分段、Windows 字体失效与缓存不刷新

## 已上线功能（本次会话）

- 批量导入：链接、B 站收藏夹/合集、RSS 订阅（30 分钟自动拉新）、**Markdown**（文件/粘贴）、**OPML**
- 抓取：trafilatura 正文、pypdf（含 arXiv）、知乎（需 Cookie）、B 站/YouTube 转写（whisper 或官方字幕）
- AI：概括（多 key 轮换 + BYOK）、**自动打标**、`/settings` 站点登录态（知乎/B站/微博/小红书）
- 阅读：两栏布局、只看概括、字号/行宽、划线批注 + 批注整理页、**金句分享图**（宋/楷/圆/黑 × 深浅）
- 视频：精确播放（本地 mp4 + HLS）、逐行字幕跟随、关键帧、**摘要时间戳跳转**
- 分享：7 位短码 `/s/<code>`、OG 卡片、微信二维码
- 基础设施：**PWA**（manifest/sw/share target）、**MCP**（`mcp/server.py`，4 个工具）、`pg_trgm` 索引、`/api/health`、`scripts/{selfcheck,selfprompt,smoke}.sh`

## 设计约束

- 视觉与 `ti.gxwtf.cn`（新版题库）对齐：oklch 语义令牌、`--brand` 品牌红、`rounded-xl` 卡片、`Button size="sm"` 筛选胶囊、导航红色下划线
- 改前端必须过 `pnpm typecheck`；**禁止在仓库裸跑 `pnpm build`**（会清空 `.next` 导致线上白屏），部署一律 `~/gxdeploy/scripts/project.sh deploy gxreading`；只能使用语义 token，禁 `#hex`、禁 `bg-xxx/15` 这类任意透明度（Tailwind 可能不生成）
- 提交：Conventional Commits + 中文；改完同时推主仓

## 已知坑（都踩过）

1. `pkill -f "xxx"` 会匹配到 SSH 自己的命令行 → 用 `fuser -k <port>/tcp`
2. `sudo -S` 读 stdin，heredoc 会抢走密码 → 先写 /tmp 再 `sudo cp`
3. GitHub 偶发拒推（TLS/commit_refs_rules）→ `git bundle` + scp 中转
4. satori（next/og）：每个 div 必须显式 `display`；字体文件被截断会报 `Offset is outside the bounds of the DataView`
5. B 站直链是 AV1 + DASH 分片，Safari 播不了 → 必须转 H.264 并切 HLS
6. `b23.tv` 短链没有 BV 号 → 入库前要 HEAD 跟随解析

## 未完成（roadmap 剩余）

- 语义检索（pgvector + 摘要 embedding）
- 全文快照（monolith 单文件 HTML，防原站失效）
- 阅读统计/回顾、TTS
- 分组分享（一次分享一个分组）

见 `docs/ROADMAP.md`。

## 远程 agent 注意

- 远程 agent **不能 sudo、不能 git push**；需要重启/推送时把命令写进交付说明，由端上或人执行
- 项目路径 `/home/gxwtf/gxwtf_reading`，部署用 `~/gxdeploy/scripts/project.sh deploy gxreading`（构建 + 快照 + 冒烟 + 失败回滚）
- 内容侧复核（2026-12-26）：`pnpm typecheck` 通过；DB `Entry` 33 条、`Highlight` 2 条、PDF 条目 1 条（id 70 → `~/reading-pdfs/bdfaa68d8984f0dc02beaca527b76f20.pdf`），`~/reading-pdfs/` 1 个 PDF（吻合）；`/tmp` 仍有 gxwtf 名下超 1 天项 `/tmp/pymp-esm2wex2/sock-15d108f35151`（12-21 起，被 `gxwtf_genbot_server` forkserver PID 3977848 持有并 LISTEN，非本站，保留未删）与 `/tmp/claude-1002/`（agent 自身工作目录，未动）；仓库无未跟踪 `.tmp/.bak`；服务 `gxreading`/`gxreading-worker`/`nginx` active，`gxreading-dav`/`gxreadest` inactive（属预期）；磁盘 95%（103G 可用，昨 94%/121G，单日又少 18G，仍非本站（仓库 1.1G））；`gx-bookmeta.timer` 仍 active 每 6 小时失败（最近 12-25 23:15，`worker/enrich_isbn.py` 不存在），已连续 26 天，仍待停用（需 root 权限）
- 内容侧复核（2026-12-27）：`pnpm typecheck` 通过；DB `Entry` 33 条、`Highlight` 2 条、PDF 条目 1 条，`~/reading-pdfs/` 1 个 PDF（吻合）；`/tmp` 无 gxwtf 名下超 1 天项（12-26 记录的 `/tmp/pymp-esm2wex2` 已自行清理），仓库无未跟踪 `.tmp/.bak`；服务 `gxreading`/`gxreading-worker`/`nginx` active，`gxreading-dav`/`gxreadest` inactive（属预期）；磁盘 96%（85G 可用，昨 95%/103G，单日又少 18G，仍非本站）；`gx-bookmeta.timer` 仍 active 每 6 小时失败（`worker/enrich_isbn.py` 不存在），已连续 27 天，仍待停用（需 root 权限）
- 内容侧复核（2026-12-28）：`pnpm typecheck` 通过；DB `Entry` 33 条、`Highlight` 2 条、PDF 条目 1 条（id 70 带 pdfPath → `~/reading-pdfs/bdfaa68d8984f0dc02beaca527b76f20.pdf`），`~/reading-pdfs/` 1 个 PDF（吻合）；`/tmp` 无 gxwtf 名下超 1 天项（已清理，剩 13G 均为 aabbccddwasd 名下，非本站未动），仓库无未跟踪 `.tmp/.bak`；服务 `gxreading`/`gxreading-worker`/`nginx` active，`gxreading-dav`/`gxreadest` inactive（属预期）；磁盘 97%（70G 可用，昨 96%/85G，单日又少 15G，大头为 photos/jingshibang/immich 等非本站目录，本站仓库 1.1G）；`gx-bookmeta.timer` 仍 active 每 6 小时失败（最近 12-27 23:15 exit 2，`worker/enrich_isbn.py` 不存在），已连续 28 天，仍待停用（需 root 权限）
- 内容侧复核（2026-12-29）：`pnpm typecheck` 通过；DB `Entry` 33 条、`Highlight` 2 条、PDF 条目 1 条（带 pdfPath），`~/reading-pdfs/` 1 个 PDF（`bdfaa68d8984f0dc02beaca527b76f20.pdf`，吻合）；`/tmp` 清掉 gxwtf 名下超 1 天项（tsx 缓存、Edge 临时目录、gx-preview-shots 等约 20 项，均无进程占用），清理后 `/` 99%→26G 可用（昨 70G，单日再少 ~44G，仍非本站，本站仓库 1.1G）；仓库无未跟踪 `.tmp/.bak`；服务 `gxreading`/`gxreading-worker`/`nginx` active，`gxreading-dav`/`gxreadest` inactive（属预期）；`gx-bookmeta.timer` 仍 active 每 6 小时失败（最近 12-28 23:15，`worker/enrich_isbn.py` 不存在），已连续 29 天，仍待停用（需 root 权限）
- 内容侧复核（2026-12-30）：`pnpm typecheck` 通过；DB `Entry` 33 条、`Highlight` 2 条、PDF 条目 1 条（id 70 带 pdfPath），`~/reading-pdfs/` 1 个 PDF（`bdfaa68d8984f0dc02beaca527b76f20.pdf`，吻合）；`/tmp` 无 gxwtf 名下超 1 天项，仓库无未跟踪 `.tmp/.bak`；服务 `gxreading`/`gxreading-worker`/`nginx` active，`gxreading-dav`/`gxreadest` inactive（属预期），站点 `/` 307、`/api/health` 200、`/books` 404；磁盘 64%（650G 可用，昨 99%/26G，说明期间已大量释放，非本站）；`gx-bookmeta.timer` 仍 active 每 6 小时失败（最近 12-29 21:55，`worker/enrich_isbn.py` 不存在），已连续 30 天，仍待停用（需 root 权限）
