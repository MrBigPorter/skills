# 生命周期文档覆盖清单

按档位取用，不是每个项目都要全部。写或校准内容前先按 `fact-sources.md` 核对真实来源。

## 档位

| 档位 | 适用 | 必选文档 |
|---|---|---|
| 1 最小 | 任何项目 | 根 `README.md` |
| 2 可部署服务 | 上线、要发布 | + `docs/README.md`、`deploy/README.md`、`runbook.md`、`release.md`、`production.md`、`environment.md`、`testing.md`、`maintenance.md` |
| 3 多组件 | 队列、worker、缓存、对象存储 | + `architecture.md`、`database.md`、`docs/features/*.md`（按功能的需求讲解与流程）、`observability.md`、`incident-response.md`、`ops-cheatsheet.md` |
| 4 协作 / 交接 | 多人、长期维护 | + `onboarding.md`、技术栈基线、ADR、`changelog.md` |
| 5 安全 | 有真实用户或密钥 | + `security-checklist.md` |

## 五阶段覆盖清单

### 开发
- [ ] `README.md`：是什么、快速开始、接口/入口、常用命令、目录结构
- [ ] `docs/README.md`：文档地图 + 写作规范 + 权威来源
- [ ] `docs/features/<feature>.md`：按功能的需求讲解；先一句话和场景例子，再讲行为和失败，最后讲实现；声明非权威并链接权威规格
- [ ] `environment.md`：配置项、环境变量、工具与版本
- [ ] `testing.md`：测试分层、命令、门禁
- [ ] `onboarding.md`：30 分钟跑通、必读顺序、交接清单

### 部署
- [ ] `deploy/README.md`：首次准备、部署、回滚、Secrets
- [ ] `release.md`：发布前检查、禁止发布条件、回滚判定、发布记录
- [ ] `changelog.md`：版本变更（对外发布时）

### 生产
- [ ] `production.md`：拓扑、资源、配置与密钥、备份恢复、目标（RPO/RTO）、上线检查
- [ ] `architecture.md` / `database.md`：结构、并发、表设计
- [ ] 备份恢复演练记录（真跑后写）

### 运营
- [ ] `runbook.md`：按场景的可复制命令，告警处置
- [ ] `observability.md`：指标、日志、告警规则与入口
- [ ] `incident-response.md`：分级、流程、升级、复盘模板
- [ ] `ops-cheatsheet.md`：一页排障命令卡
- [ ] `bugs.md` / 演练记录（按需）

### 维护
- [ ] `maintenance.md`：例行维护表、依赖升级、数据保留期
- [ ] 技术栈基线（`docs/adr/0000-tech-stack.md` 或 `docs/tech-stack.md`）：按运行时/分层列全当前选型与版本、规划项、许可、版本锁、后置与不做
- [ ] ADR 决策记录（单项取舍；不要代替技术栈基线）
- [ ] 文档保鲜：链接检查、索引登记、状态与核对日期

## 常见缺口（优先补）

1. 有备份命令，没有恢复演练记录。
2. 有部署命令，没有发布前检查与回滚判定。
3. 有告警规则，没有事故分级与复盘模板。
4. 有清理任务，但没有统一的维护频率表与保留期表。
5. 有文档，但没有索引、更新日期与链接检查。
6. 技术栈只列框架名词，缺版本、职责、边界或只写了总表。
7. 把规划、声明但未接入的工具写成已落地；与 manifest/workflow/代码漂移。
8. 文档为了简短删掉关键事实，或保留大段重复理由。
9. 功能文档一上来就写表结构、字段、事务和代码名，没有先说“做什么”和场景例子。
10. 讲解文档没有声明非权威、没链接 spec/design，导致两边说法不一致。
