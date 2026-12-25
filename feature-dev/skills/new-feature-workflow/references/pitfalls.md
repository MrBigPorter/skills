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

- 现象：接口方法用 `EnsureBaseline`、`LockCurrent`、`FindCurrent`、`InsertVersion`、`AdvanceHead` 等自定义名，每次都要先翻译才知道是增删改查；还容易把「加锁读」误读成独立业务流程。
- 触发：写实现时随手起名，没有在契约阶段先钉接口名和动作语义。
- 对策：函数/接口名一律以 CRUD 动词开头：`Create*` / `Get*` / `List*` / `Update*` / `Delete*`；不存在才创建用 `Create*IfAbsent`，加锁读用 `Get*ForUpdate`；避免 `Ensure*` / `Advance*` / `Insert*` 等需要翻译的名字；已有 `Find*` 可保留，新增读取用 `Get*` / `List*`；改名同步端口定义、design 端口表与 tasks。
