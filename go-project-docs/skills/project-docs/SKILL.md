---
name: project-docs
description: 为新项目搭建或补齐全生命周期文档（开发、部署、生产、运营、维护），按模板生成文档骨架并做链接/索引检查。Use when the user says 搭文档、补文档、文档骨架、项目文档不全、docs 检查、docs-check、新项目文档、生产基线、发布规范、事故响应、维护手册、上手交接.
---

# 项目全生命周期文档

按「开发 → 部署 → 生产 → 运营 → 维护」给项目搭文档骨架或查缺。**命名清晰、职责单一、少写文案**：优先清单、表格、链接，不写解释性长段。

## 红线

- 不编造：命令、端口、阈值、演练结果必须来自项目真实内容；未执行的事标「待办」。
- 不重复：能指向已有文档就不复述命令或配置。
- 不覆盖：项目已有文档先读再改；模板只作为骨架，按项目裁剪。
- 每篇 60–120 行；只回答一件事。

## 模式 A：新项目起步（搭骨架）

1. 先问 3 个问题（决定档位，见 `references/doc-map.md`）：
   - 是否真的上线 / 有服务器？
   - 是否有异步链路或多组件（队列、worker、缓存、对象存储）？
   - 是否多人协作或需要交接？
2. 按档位选模板：最小档只拷贝 `docs/README.md` 与 `runbook`；上线服务加 `production`、`release`、`maintenance`；有异步链路加 `incident-response`；协作加 `onboarding`。
3. 从 `templates/` 复制到项目 `docs/`，把 `<...>` 占位符换成项目真实值（项目名、命令、端口、目录、路径）。没有的信息留 `待办`，不要编。
4. 复制 `scripts/check-docs.sh` 到项目 `scripts/`，在 Makefile 加 `docs-check` 目标并接入 CI。
5. 跑一次检查，列出还缺的项。

## 模式 B：迭代 / 发布收尾

1. 更新 `README.md` 的当前状态与「文档」索引。
2. 本迭代涉及的命令、配置、接口、保留期同步到对应文档。
3. 新文档登记到 `docs/README.md`。
4. 跑 `make docs-check`；链接或索引失败必须修到通过。

## 模式 C：查缺（文档审计）

1. 读 `references/doc-map.md`，逐阶段对照项目现有 `docs/` 与 `deploy/`，不看 OpenSpec 也成立。
2. 输出缺口表：阶段 → 缺什么 → 为什么重要 → 建议模板。
3. 优先补：生产基线、发布规范、事故响应、例行维护、上手交接、文档规范。
4. 用户确认后再写，先写一篇确认风格再批量补齐。

## 可选增强文档

项目需要时再从 `templates/` 加入：`adr.md`（决策记录）、`security-checklist.md`（安全基线）、`ops-cheatsheet.md`（值班速查）、`changelog.md`、`drill-record.md`、`postmortem.md`。

## 资源

- 档位与覆盖清单：`references/doc-map.md`
- 文档模板：`templates/`
- 检查脚本：`scripts/check-docs.sh`（`REQUIRED_DOCS` 可指定必须被 `docs/README.md` 索引的文件）
