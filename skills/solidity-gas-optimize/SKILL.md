---
name: solidity-gas-optimize
description: 写新 Solidity 合约或评审代码时，按 Gas 优化清单逐项检查可省 Gas 的写法（storage 打包、缓存 SLOAD、calldata、unchecked 循环、批量汇总、事件代替存储等），只给建议不盲改。Use when writing/reviewing Solidity code, the user asks "有没有能省 gas 的 / 怎么优化 gas / gas 优化检查", or before finishing a lesson contract.
---

# Solidity Gas 优化检查清单

写合约 / 评审时按清单自查，**先正确后优化**。需要「朴素版 vs 优化版实测数据」时改用 `solidity-gas-compare` skill；这里是写代码时的优化线索与红线。

## 触发时机

- 新写合约、改合约时
- 评审（`solidity-code-review`）附带检查
- 用户问「能省 gas 吗」「有没有优化空间」

## 检查清单（逐项过，命中才建议）

1. **storage 打包**：连续声明的小类型（`uint8`/`uint16`/`bool`/`address` 等，总和 ≤32 字节）会被压进同一 slot；检查是否被 `uint256` 隔开导致没法打包。⚠️ 升级合约不能动已有变量顺序。
2. **缓存 storage 变量**：循环里或函数里多次读同一个 storage 变量（尤其 `mapping`/数组长度），先读到局部变量或 `User storage u = users[x]` 复用指针，避免重复 SLOAD。
3. **`calldata` 代替 `memory`**：只读的数组/struct 参数用 `calldata`。
4. **循环写法**：`++i` 优先 `i++`；循环计数器用 `unchecked { ++i; }`；缓存 `arr.length`；必要时反向遍历。
5. **批量操作**：先循环汇总 `totalAmount` → 一次检查余额 → 一次扣发送方 → 再循环发放；限制批量长度（防 Gas DoS）；大数组考虑分页/拉取模式。
6. **事件代替存储**：只供链下查询的历史/日志用 `event`，不要 push 进 storage 数组；合约内需要读的才用 storage。
7. **`constant` / `immutable`**：编译期固定值用 `constant`，构造期确定用 `immutable`（不占 storage slot）。
8. **自定义 error 代替长 revert 字符串**：`error X(); revert X();` 比 `require(cond, "long string")` 省 Gas。
9. **`external` 优先**：外部可见函数优先 `external`（参数可直接从 calldata 读）。
10. **`delete` 退槽位**：清零 storage 可退部分 Gas（如移除白名单、清空订单）。
11. **短路顺序**：`require` / `&&` / `||` 中便宜的判断放前面，贵的（如外部调用、复杂计算）放后面。
12. **`unchecked` 只用于数学上确定不溢出的场景**：循环计数、已检查范围的加减；**绝不放余额/金额减法**。
13. **位运算压缩**：多个 `bool`/小整数可考虑 `uint256` 位掩码（场景少见，只在大规模存储时值得）。
14. **避免不必要的 SLOAD 重复**：同一函数多次 `balances[user]` 先存局部变量。

## 红线

- **先正确后优化**：不为了省一点点 Gas 牺牲可读性、安全；收益小到不值得就写明「不值得」。
- **升级合约**（可升级代理的实现）**不能改已有变量顺序/类型**，否则 storage 错位。
- `unchecked` 必须能证明不会溢出，否则不用（0.8 默认检查保底）。
- **禁止估算代替实测**：涉及结论的数据必须用 `solidity-gas-compare` 实测。

## 输出格式（评审/自查时）

- 命中项：`file:line` + 现状 + 建议怎么写 + 预计省在哪（少一次 SSTORE / SLOAD / 不再打包浪费等）
- 未命中：不用列
- 提示「需实测对比」的项，交给 `solidity-gas-compare` 跑数据并写 `Gas 对比.md`
- 用【业务】【坑】【面】标注关键点，给用户保留可读性优先的选择
