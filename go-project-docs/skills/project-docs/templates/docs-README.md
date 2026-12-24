# 文档地图与写作规范

> 阶段：全局 | 最后更新：<YYYY-MM-DD> | 关联：[../README.md](../README.md)

本目录按「开发 → 部署 → 生产 → 运营 → 维护」组织。只保留已有文档，删掉不适用行。

## 一、文档地图

### 开发
| 文档 | 用途 |
|---|---|
| [../README.md](../README.md) | 总入口：快速开始、入口一览、常用命令 |
| `features/` | 按功能的需求讲解与流程（非权威；冲突以 spec/design 为准） |
| [environment.md](environment.md) | 配置项、环境变量、工具版本 |
| [testing.md](testing.md) | 测试分层、命令、门禁 |
| [onboarding.md](onboarding.md) | 新人上手与交接 |

### 部署
| 文档 | 用途 |
|---|---|
| [../deploy/README.md](../deploy/README.md) | 首次准备、部署、回滚、Secrets |
| [release.md](release.md) | 发布规范：检查清单、禁止发布条件、回滚判定 |

### 生产
| 文档 | 用途 |
|---|---|
| [production.md](production.md) | 生产基线：资源、备份、RPO/RTO、上线检查 |
| [architecture.md](architecture.md) / [database.md](database.md) | 架构与设计 / 数据模型 |

### 运营
| 文档 | 用途 |
|---|---|
| [runbook.md](runbook.md) | 按场景的可复制命令、告警处置 |
| [observability.md](observability.md) | 指标、日志、告警入口 |
| [incident-response.md](incident-response.md) | 事故分级、响应流程、复盘模板 |
| [ops-cheatsheet.md](ops-cheatsheet.md) | 一页排障命令卡 |

### 维护
| 文档 | 用途 |
|---|---|
| [maintenance.md](maintenance.md) | 例行维护表、依赖升级、数据保留期 |
| `decisions/` | ADR 决策记录（按需） |

### 演练与报告
| 文档 | 用途 |
|---|---|
| `drills/` | 演练与复盘记录（`YYYY-MM-DD-主题.md`） |

## 二、写作规范

- **一页一事**：每篇只回答一个问题；能指向别的文档就不复述命令或配置。
- **优先表格与清单**：步骤用编号，检查项用 `- [ ]`，配置/保留期用表格。
- **命名**：文件名 kebab-case；功能讲解放 `features/`；演练与报告用 `YYYY-MM-DD-主题.md`；历史记录不改结论。
- **标题**：首行 `# 标题`；章节用 `## 一、二、三、`，小节用 `### 1.1`。
- **元信息**：新增文档在标题下第一行写 `> 阶段：… | 最后更新：YYYY-MM-DD | 关联：[链接]`。
- **需求讲解**：功能文档先一句话和场景例子，再讲行为和失败，最后讲实现；正文不出现未解释的专业名词，末尾附「人话 ↔ 代码名词」对照；声明非权威并链接权威 spec/design。权威规格保留精确术语，开头提供人话对照并链接讲解文档。
- **链接**：只用相对路径。
- **只写真实结果**：数字和输出必须来自实际执行；没做的事标「待办」。

## 三、文档模板

- 需求讲解：使用 skill 的 `templates/requirement-explanation.md`，放到 `features/<feature>.md`
- 操作手册：[runbook.md 模板骨架](runbook.md)
- 演练记录：[drill-record.md 模板](drill-record.md)
- 事故复盘：[postmortem.md 模板](postmortem.md)

## 四、维护约定

- 迭代结束：更新 `README.md` 当前状态与 `roadmap.md`，新文档登记到本索引。
- 链接检查：`make docs-check`（接入 CI）。
