# 部署

阅读收集使用独立的统一部署器，工具仓库位于 `~/gxdeploy`（GitHub `gxwtf/deploy`）；部署脚本、项目清单和工具文档已迁出本仓库。

常用命令：

```bash
~/gxdeploy/scripts/project.sh deploy gxreading    # 构建 → 快照 → 切换 → 重启 → 冒烟
~/gxdeploy/scripts/project.sh rollback gxreading  # 回滚
~/gxdeploy/scripts/project.sh log                 # 最近 20 条部署记录
```

阅读收集的项目级冒烟断言在本仓库 `scripts/deploy-smoke.sh`，部署时由部署器自动调用。

构建验证、状态目录、保留策略和限制见 `~/gxdeploy/docs/DEPLOY.md`；Agent / DSH 接入见 `~/gxdeploy/docs/AGENT-INTEGRATION.md`。
