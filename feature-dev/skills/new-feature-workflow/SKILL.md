---
name: new-feature-workflow
description: >
  新功能/新迭代的标准开发流程：定位 → 调研（强制产出技术栈现状卡）→ 契约（接口对齐点清单）
  → 实现（测试先行，明确谁写代码）→ 评审 → 真实链路验证 → 复盘。
  Use when the user asks to 开发新功能 / 加一个模块 / 新迭代 / 新任务开发 / 新 change / 加个 feature，
  or before starting any non-trivial feature work.
---

# 新功能开发流程（new-feature-workflow）

先摸清现有代码的技术栈，再钉死接口，再测试先行，最后真跑一次。每个阶段都有**谁做 / 产出 / 卡点**。

## 何时用

- 要开发一个非平凡的新功能、新迭代、新模块、一次 change。
- 不适用：单行 bug 修复、纯文档改动、纯重构（用 `code-review` 或直接改）。
- 小改动走短路径：**阶段 1（技术栈现状卡）+ 阶段 5（真实链路验证）**。

## 开工前必输出：本次分工声明

先读项目 `CLAUDE.md` / `README.md`，定模式，然后**第一句**输出一行声明（用户能立刻纠正）：

> 本次模式：A（你写产品代码）｜AI 负责：调研、规格、测试矩阵、跑测试、评审、真实验证｜你负责：产品代码 + 确认契约

| 模式 | 产品代码谁写 | AI 负责 | 适用 |
|---|---|---|---|
| A | 你 | 调研、规格、测试/矩阵、跑红绿、评审、真实验证 | CLAUDE.md 写明「产品代码由用户编写」（如 homework4） |
| B | TDD subagent | 同上 + 按 task 派 subagent 写代码 | 允许 AI 改产品代码的项目 |

CLAUDE.md 没写清楚时，问一句再定。

## 流程总表

| 阶段 | 谁做 | 产出 | 卡点 |
|---|---|---|---|
| 0 定位 | AI | 项目约定一行：代码谁写、规格目录、验证命令 | 你纠正后才往下 |
| 1 调研 | AI 只读 subagent | 调研报告 + **技术栈现状卡**（带 `文件:行号`） | 卡里有「未知」→ 停下补查，不许进阶段 2 |
| 2 契约 | AI 起草，你拍板 | 规格 + **接口对齐点清单**（写进项目规格目录） | 你确认对齐点（尤其 DB 字段）后才进实现 |
| 3 实现 | 模式 A / B | 测试先行；见下 | 测试没先红过，不算完成 |
| 4 评审 | AI | 对齐点逐条核 + mock 检查 + 文档一致性 + blocker/major/minor | blocker 修完才进阶段 5 |
| 5 真实链路 | AI 执行并附证据 | 真实跑一次（不等定时、保留原调度） | 没证据 = 未通过 |
| 6 复盘 | AI 写，你看 | retrospective.md + 新坑进 `references/pitfalls.md` | 你决定哪些坑升格为规则 |

---

### 阶段 0：定位（AI）

读 `CLAUDE.md`、`README.md`、`Makefile` / `package.json`、现有规格目录，输出一行：

```
代码谁写：你｜规格目录：openspec/changes/<change>/｜验证命令：make verify
```

### 阶段 1：调研（AI 派只读 subagent）

派 1–2 个只读 subagent（大项目按后端/前端分开）。prompt 硬要求：**每条结论必须带 `文件:行号`，不许凭记忆推断**。

产出两份：调研报告（现状怎么工作、要改哪些文件、可复用 vs 新增）+ 技术栈现状卡。

**技术栈现状卡模板**（每条带 `文件:行号`）：

| 项 | 写什么 |
|---|---|
| 语言/框架/依赖 | 关键依赖与版本（go.mod / package.json） |
| ORM/驱动/查询层 | GORM / pgx / sqlc；SQL 只出现在哪个目录 |
| 迁移 | 工具、目录、最近 3 个迁移文件 |
| 模型写法 | 字段类型（text / varchar / ...）、可空怎么表示（`*T` / `sql.Null*`）、GORM tag、类型转换 helper 在哪 |
| 相似模块 | 最接近的已有 1–2 个模块：复用还是新增 |
| 已知坑 | TEXT 扫描、类型转换、事务/锁注意点 |

**规则**：

- 任何一格是「未知」或为空 → 停下补查，**禁止带着未知写规格**。
- 涉及 DB 的字段类型/可空性必须从真实来源抄（`migrations/`、`models/`、`docs/database.md`），不许估。
- 用户只给了需求没给路径时，subagent 自己按关键词搜。

### 阶段 2：契约（AI 起草，你拍板）

写进项目现有规格目录（`openspec/changes/<change>/` 或 `specs/<feature>/`）：需求、非目标、数据流、任务拆分。不装 Spec-Kit，不用 `/speckit-*` 命令。

同时写一篇给人看懂的需求讲解放 `docs/features/<feature>.md`（用 `project-docs` 的 `requirement-explanation.md` 模板）：一句话 → 场景例子 → 行为与失败 → 人话 ↔ 代码名词对照 → 实现细节。它不是权威规格，与 spec/design 互链；spec/design 保留精确术语，但开头提供人话 ↔ 术语/字段对照并链接讲解文档。

必须包含**接口对齐点清单**，之后评审按它逐条核：

| 对齐点 | 写什么 |
|---|---|
| DB 字段 | 表.列、类型、可空、默认值、对应迁移文件 |
| HTTP | 方法 + 路径 + 请求/响应 JSON 字段与类型 |
| CLI / 脚本 | 参数名与值格式 |
| 内部消息 | JSON 结构 / 字段名 |
| 函数/接口命名 | 一眼看出 CRUD 动作 + 操作对象：`Create*` / `Get*` / `List*` / `Update*` / `Delete*`，方法名自带名词（如 `GetCurrentPolicy` / `UpdatePolicy`，不写含糊的 `GetCurrent` / `Update`）；不存在才创建用 `Create*IfAbsent`，加锁读用 `Get*ForUpdate`；一次写多张表/关键字段时写明目标表或字段（如 `CreateVersionAndUpdateHead`）；追加事件用 `Create<Event>`（如 `CreatePolicyAuditEvent`）对齐底层持久化动词；领域动作 `Authorize*` / `Validate*` 保留自然动词，不硬套 CRUD；避免 `Ensure*` / `Advance*` / `Insert*` / `Emit*` / `Set*` 等需要翻译的名字；改名同步端口、design 与 tasks |
| 需求 → 测试 | 每条需求对应测试用例名（先定名，阶段 3 用） |

需要做需求澄清时用 `superpowers:brainstorming`。**卡点**：用户逐条确认对齐点（尤其 DB 字段）后才进实现。

### 阶段 3：实现（按模式）

一律测试先行：先定/写测试 → 跑出红 → 再写实现。TDD 细节用 `superpowers:test-driven-development`。

- **模式 A**：AI 写测试 + 对抗性矩阵（项目有格式就按项目，如 homework4 七行矩阵）→ 你写产品代码 → AI 跑测试、报失败原因与修复建议。AI 不改产品代码（你明确要求除外）。
- **模式 B**：按 2–5 分钟、单一职责、输入输出明确的粒度拆 task，每个 task 派一个 subagent 严格 RED → GREEN → REFACTOR。需要隔离时用 `superpowers:using-git-worktrees`。

### 阶段 4：评审（AI）

- 对齐点清单逐条核对：一致 / 不一致 + 差异 + 修复方案
- 专查 mock 蒙混：测试是否绕开真实 DB / HTTP / 迁移，只测自己 mock 的层
- 文档 ↔ 代码一致：规格里的字段、路由、行为是否落到代码
- 文档可读性：需求讲解是否先讲人话/例子、后讲实现并链接权威规格；spec/design 是否有人话对照
- 命名可读性：函数/接口名能否一眼看出增删改查、操作对象、涉及的表/字段与是否加锁（`Create*` / `Get*` / `List*` / `Update*` / `Delete*`、`Create*IfAbsent`、`Get*ForUpdate`、`CreateVersionAndUpdateHead`、`CreatePolicyAuditEvent`）；领域动作是否用自然动词；改名后端口、design、tasks 是否同步
- 扫遗漏：有没有需求没有对应测试
- 输出按 **blocker / major / minor** 分级；blocker 修完才进阶段 5

可用 `superpowers:requesting-code-review`。

### 阶段 5：真实链路（AI 执行并附证据）

- 不用 mock，不等定时/异步：真实启动，用「改条件让它立刻满足触发」的方式立刻跑一次
- 定时/循环必须保留：触发完恢复原条件
- 证据至少给一种并贴进报告：日志片段、HTTP 响应、DB 查询结果
- 没有真实证据 = 未通过；跑不了写「未验证」

参考 `superpowers:verification-before-completion`。

### 阶段 6：复盘（AI 写）

写 `retrospective.md`（放在规格目录或项目惯例位置），量化：

- 澄清时你自己没想到的问题数
- subagent 派发数、首次通过率
- 评审的 blocker / major / minor 数
- 从调研到通过的轮次

出现新的通用坑 → 追加到 `references/pitfalls.md`；你决定是否升级成 CLAUDE.md 规则。

**经验沉淀（每个需求必做）**：

1. 把本次可复用的规则写进持久记忆（项目 memory 目录，并在 `MEMORY.md` 加索引），不只留在对话里。
2. 把跨项目通用经验写进本插件 repo 的 `references/pitfalls.md` 或对应 skill 规则，并同步更新本文的命名/评审对齐点；发版时升级 `feature-dev/.claude-plugin/plugin.json` 的 `version`。
3. 项目级硬规则同步到项目 `docs/standards/`，权威文档只写一次；改接口/端口时同步 `ports.go`、design 与 tasks。
4. 在报告里写清已写入的文件与验证结果。

---

## 护栏

- 不跳过阶段 1；技术栈卡有「未知」不许写规格
- 不先写产品代码再补测试
- 不靠记忆下结论，每条带 `文件:行号` 或命令输出
- 模式 A 不擅自改产品代码
- 真实链路验证不能删掉原定时/循环
- 不伪造证据；跑不了就写「未验证」

## 参考

- `references/pitfalls.md`：跨项目坑位清单
- 相关 skill：`superpowers:brainstorming`、`superpowers:test-driven-development`、`superpowers:requesting-code-review`、`superpowers:verification-before-completion`、`superpowers:using-git-worktrees`
