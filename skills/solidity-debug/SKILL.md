---
name: solidity-debug
description: 用证据优先的流程排查 Remix 或 Foundry 里的 Solidity 报错、revert、交易没效果、状态没变、Panic 码和输入编码问题。Use when the user says 报错、revert、加不进去、状态没变、交易失败、为什么不生效、debug、Remix 出问题.
---

# Solidity 排错 SOP（Remix / Foundry）

先拿证据，再下结论；一次只验证一个假设，不连续盲改。

## 流程

1. **读完整报错**
   - 复制/读全：`revert` 原因字符串、Panic 码、`decoded input`、`decoded output`、`from`、`to`、`value`、`status`、`logs`。
   - 区分：编译错误 / 交易 revert / ABI 编码错误 / 只是查询结果不符合预期。
2. **确认交互方式**（Remix 高频坑）
   - 用户点的是只读查询（蓝色 call）还是写函数（transact）？直接点 `votesFor()` 不会触发 `vote()`。
   - 部署地址是否最新、是否与查询面板是同一个合约（改代码后要重新编译 + 重新 Deploy；旧面板还在，容易点错）。
   - 顶部 Account 切换后 `msg.sender` 变了：是否已经投过/操作过（如 `hasVoted[address]` 为 `true`）。
   - `VALUE` 是否为 0（非 `payable` 函数带 value 会回滚）。
   - 输入编码：`bool` 填 `true`/`false`；`address` 是 `0x` + 40 位十六进制；`bytes32` 是 `0x` + 64 位十六进制；`public` 数组 getter 需下标；不要留空输入框。
3. **前后快照对比**
   - 操作前查：相关状态 getter、余额、权限、开关。
   - 执行一次写操作。
   - 操作后再查同一组 getter；不一致时判断是交易没成功还是写错变量。
4. **最小复现**
   - 用新部署的合约 + 干净 Account + VALUE 0，只调一个函数一次，看 `decoded input` 是否如预期。
5. **对照已通过的测试**
   - 若 `forge test --match-path test/lessonX/...` 全部通过，说明合约逻辑大概率正确，问题在环境/操作：旧字节码、地址错、Account、VALUE、输入格式。
   - 若没有测试或测试同样失败，写一个最小的 Foundry 测试复现（`vm.prank`、`vm.expectRevert`、`vm.store`）。
6. **查 Panic 码 / 常见陷阱**：读同目录 `references/remix-pitfalls.md`。
7. **输出结论**
   - 根因（一句话）+ 证据（哪条报错/哪个地址/哪个输入）+ 最小修复或操作步骤。
   - 若根因是用户代码 bug：只给提示和修改方向，不直接重写整个文件（除非用户要求修）。
   - 若属阻塞问题：更新该课 `TASK.md` 的 `当前问题`/`下一步`/`更新`，刷新看板，回复末尾附「进度更新」。

## 反模式

- 没看到 `decoded input` / tx status 就猜「可能是 gas 不够」。
- 同时改多个地方或连试多种修复，导致无法判断哪个生效。
- 忽略 `from`/`to` 地址，对着旧部署面板排查半天。
- 用户贴的只是 getter 查询结果时，先要求贴出对应写操作（transact）的结果或报错。
