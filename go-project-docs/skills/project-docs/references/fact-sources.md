# 事实来源映射

写文档或校准旧文档前按主题取证。旧文档、注释、聊天记忆只能作为线索；代码、配置与清单冲突时以可执行事实为准。

| 文档内容 | 优先事实来源 | 必须核对 |
|---|---|---|
| 语言、运行时、直接依赖、版本 | `go.mod`/`go.sum`、`pyproject.toml`/`uv.lock`、`package.json`/lockfile、`Cargo.toml`/`Cargo.lock` 等 | 精确版本；direct/dev/optional 区分；已使用还是仅声明 |
| 构建与容器 | `Dockerfile`、`compose*.yaml`、`.dockerignore` | 多阶段、基础镜像 tag/digest、构建参数、运行用户、端口、healthcheck、只读/降权配置 |
| 部署与 CI/CD | `.github/workflows/*`、CI 配置、`Makefile`、`deploy/*`、`scripts/*` | 触发条件、registry、目标主机/目录、步骤顺序、失败回滚范围、未实现项 |
| 配置与密钥 | `*.example`、非密钥 YAML、配置加载代码、`.gitignore` | 优先级、prod 校验、注入方式、`_FILE` 是否实现；只读示例模板，不读或输出真实 `.env` 值 |
| 命令与门禁 | `Makefile`、package scripts、`scripts/` | 目标是否存在、缺环境是失败还是跳过、是否接入 Makefile/CI |
| 测试与质量工具 | 测试目录与 helper、lint/format 配置、覆盖率配置 | 已落地测试分层；工具是已接入门禁还是仅有配置 |
| 代码结构与边界 | `cmd/`、`internal/apps`、`internal/modules`、`internal/platform`、测试目录 | 进程入口、装配位置、分层和 import 方向、中间件顺序、事务与关闭顺序 |
| 数据库与迁移 | `migrations/`、数据库访问代码、`docs/database.md` | ORM/驱动边界、迁移工具与 up/down、角色分离、就绪探针检查项 |
| 运维、观测、备份 | compose healthcheck/logging、探针 handler、运行脚本、runbook | 已自动化 vs 手工步骤；演练是否真执行（未执行标「待办/未验证」） |
| 许可与合规 | 依赖清单、仓库 LICENSE/NOTICE、模型来源记录 | 已确认许可、待确认项、禁止引入项 |

## 核对规则

1. 先列取证范围再下结论；文档中只写事实与结论，不粘贴密钥、连接串、真实主机或未脱敏数据。
2. 代码/配置与文档冲突时，修文档并说明偏差；无法确认的旧说法标「未验证」，不能继续当现状。
3. 只出现在设计、OpenSpec、roadmap 或注释里，而依赖/代码/流程中不存在的，标「规划中」，不要写成「已落地」。
4. 命令必须确认存在且路径正确；没有实际运行过的命令或演练标「未验证」。
5. 每篇技术类文档在文末记录核对日期与事实源类型（例如「2026-12-24 核对：go.mod、Dockerfile、workflow、代码」）。
