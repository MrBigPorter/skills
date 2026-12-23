---
name: solidity-test-review
description: 评审 Foundry 测试的覆盖与质量：对照 TASK.md 验收标准与测试维度卡.md 的 8 组维度（功能/对抗/时序/不变量/经济/质检/工程/方法）逐项查缺口，找断言/隔离/边界/fuzz 问题。Use when the user says 检查测试、测试评审、测试覆盖够不够、测试写得全吗、review tests、测试缺口、按维度卡查测试.
---

# Foundry 测试评审（8 维覆盖 + 质量）

用于用户自己写了测试、或想检查已有测试是否覆盖充分时。**写测试**走 `solidity-lesson-finish`；这里是评审与找缺口。

## 流程

1. **读材料**
   - `test/lessonX/*.t.sol`（或用户指定的测试文件），完整读。
   - `src/lessonX/TASK.md`（验收标准与任务卡）、`测试维度卡.md` 中该课条目、`src/lessonX/NOTES.md`（若有）。
2. **跑测试（如实报告）**
   - `forge test --match-path test/lessonX/*.t.sol`（或按用户路径）确认是否全过及通过数。
   - 需要看细节时 `forge test --match-test <name> -vvv`。
3. **按 8 组维度逐项对照**（`测试维度卡.md` 模板）
   - 组1 功能：正向 / 反向 / 边界（0、1、空、`type(uint256).max`、越界）/ 状态机 / 事件与返回值 / 权限矩阵
   - 组2 对抗：攻击面（重入/权限/签名/随机/预言机/MEV/DoS/代币兼容/升级）及防御
   - 组3 时序：多用户顺序 / 连续交易 / 时间与区块变量（`vm.warp`）
   - 组4 不变量：守恒 / 偿付 / 权限 / 升级前后存储兼容
   - 组5 经济：舍入 / 费用 / 攻击盈利性 / Gas 对比（有对比点应有实测断言）
   - 组6 质检：断言明确、能否被变异骗过、差分对照、用例隔离
   - 组7 工程：`forge build`、测试路径、通过数
   - 组8 方法：`testFuzz_*`（`vm.assume` 防止退化输入）、invariant/符号执行 N/A 原因
   - 每项标：已覆盖 / 缺口 / N/A（写原因）。
4. **检查测试质量常见问题**
   - 只调用不断言（必须 `assertEq` 等）
   - revert 断言不具体：用 `vm.expectRevert("原因")` / 自定义 error 编码 / `abi.encodeWithSignature("Panic(uint256)", 0x11)`
   - 状态被前一个测试污染（没用 `setUp()` 重置）
   - `vm.prank` 是否只对下一次调用生效、是否配 `vm.startPrank`/`stopPrank`
   - fuzz 输入未 `vm.assume` 或范围过大导致无意义回滚
   - Gas 测试是否先 warm 再 `vm.snapshotGasLastFrame`（避免冷/暖混比）
   - 事件断言：`vm.expectEmit` 顺序与 `indexed` 匹配
5. **输出（简洁，按优先级）**
   - 结论：通过 / 需补（几处缺口）
   - 按组列缺口：缺哪组 → 缺什么场景 → 建议补的用例方向（可给函数名/断言方向，不整段贴代码）
   - 质量类问题：`file:line` + 问题 + 怎么改
   - N/A 说明
   - 相关点标【业务】【坑】【面】
6. **更新进度**
   - 若缺口阻塞验收：更新 `src/lessonX/TASK.md` 的 `当前问题`/`下一步`/`更新`，状态按需（`进行中`/`卡住`）。
   - `node scripts/task-status.mjs && node scripts/task-status.mjs --check`。
   - 回复末尾附「进度更新」；不自动 commit。

## 红线

- **不替用户改测试或 `MyVersion.sol`**（用户明确说「帮我补测试/修测试」才动手）。
- 不把未跑过的测试说成通过；失败如实贴输出。
- 不修改 `lesson*/` 课程目录。
- 只列真实缺口，不堆凑数；测试已覆盖的组简短给「通过」即可。
