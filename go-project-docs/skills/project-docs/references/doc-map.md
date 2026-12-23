# 生命周期文档覆盖清单

按档位取用，不是每个项目都要全部。

## 档位

| 档位 | 适用 | 必选文档 |
|---|---|---|
| 1 最小 | 任何项目 | 根 `README.md` |
| 2 可部署服务 | 上线、要发布 | + `docs/README.md`、`deploy/README.md`、`runbook.md`、`release.md`、`production.md`、`environment.md`、`testing.md`、`maintenance.md` |
| 3 多组件 | 队列、worker、缓存、对象存储 | + `architecture.md`、`database.md`、各 `*-flow.md`、`observability.md`、`incident-response.md`、`ops-cheatsheet.md` |
| 4 协作 / 交接 | 多人、长期维护 | + `onboarding.md`、ADR、`changelog.md` |
| 5 安全 | 有真实用户或密钥 | + `security-checklist.md` |

## 五阶段覆盖清单

### 开发
- [ ] `README.md`：是什么、快速开始、接口/入口、常用命令、目录结构
- [ ] `docs/README.md`：文档地图 + 写作规范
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
- [ ] ADR 决策记录（关键取舍）
- [ ] 文档保鲜：链接检查、索引登记、状态日期

## 常见缺口（优先补）

1. 有备份命令，没有恢复演练记录。
2. 有部署命令，没有发布前检查与回滚判定。
3. 有告警规则，没有事故分级与复盘模板。
4. 有清理任务，但没有统一的维护频率表与保留期表。
5. 有文档，但没有索引、更新日期与链接检查。
