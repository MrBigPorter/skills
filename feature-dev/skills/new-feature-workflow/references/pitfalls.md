# 跨项目坑位清单

由新功能流程的阶段 6（复盘）追加。每条格式固定：模式名 / 现象 / 触发 / 对策。追加前先搜有没有同名条目，有就补现象，不重复建。

---

## action-vs-narrative-separation

- 现象：Claude 写完长文（文章、报告、摘要）后，把「输出完成」当成「动作完成」，跳过后续工具调用（写文件、执行脚本）。
- 触发：先让模型生成内容、再要求执行 action 的场景，尤其中长输出。
- 对策：内容生成阶段和 action 执行阶段显式分开，中间插阶段标记或 checklist，强制模型在输出后进入 action 阶段。

## sql-text-column-no-type-spec

- 现象：规格写完、写到数据库层才发现没扫技术栈（用没用 GORM、列是 TEXT 还是 VARCHAR、可空值用什么类型接），返工改文档。
- 触发：没有先读 `migrations/`、`models/`、`docs/database.md` 就写 spec。
- 对策：阶段 1 必出「技术栈现状卡」，DB 字段的类型/可空/默认值必须从 `migrations/` 抄，带 `文件:行号`；有「未知」不许进规格。

## function-naming-crud-verbs

- 现象：接口方法用 `EnsureBaseline`、`LockCurrent`、`FindCurrent`、`InsertVersion`、`AdvanceHead`、`EmitPolicyAudit`、`CreateVersionAndSetCurrent` 等自定义名，每次都要先翻译才知道是增删改查；还容易把「加锁读」误读成独立业务流程，或看不懂一次调用改了哪张表。
- 触发：写实现时随手起名，没有在契约阶段先钉接口名、操作对象和涉及的表/字段。
- 对策：函数/接口名以 CRUD 动词开头并自带操作对象：`Create*` / `Get*` / `List*` / `Update*` / `Delete*`（如 `GetCurrentPolicy` / `UpdatePolicy`，不写含糊的 `GetCurrent` / `Update`）；不存在才创建用 `Create*IfAbsent`，加锁读用 `Get*ForUpdate`；一次写多张表或关键字段时在名字里写出目标表/字段（`CreateVersionAndUpdateHead` 表示插入版本并更新 head）；追加事件用 `Create<Event>` 对齐底层持久化动词（`CreatePolicyAuditEvent`）；领域动作 `Authorize*` / `Validate*` 保留自然动词，不硬套 CRUD；避免 `Ensure*` / `Advance*` / `Insert*` / `Emit*` / `Set*` 等需要翻译的名字；已有 `Find*` 可保留，新增读取用 `Get*` / `List*`；改名同步端口定义、design 端口表、tasks 与命名规范。

## lessons-only-in-conversation

- 现象：一次需求中已经被用户纠正过的命名/分层/流程经验只留在当前对话，上下文压缩或下次需求又重新踩同一坑。
- 触发：完成需求或复盘时只改代码，没有把可复用规则写回持久记忆和 SSD 的 Claude 插件 skill。
- 对策：每个需求收尾都做「经验沉淀」：写入项目持久记忆（含 `MEMORY.md` 索引）和 SSD 插件 repo（`feature-dev` 的 `references/pitfalls.md` / 对应 skill 规则）；跨项目经验更新插件版本，项目级硬规则同步 `docs/standards/`；在最终报告写明写入位置与验证结果。
