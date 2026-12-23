---
name: solidity-security-review
description: 评审 Solidity 合约时按安全检查清单逐项排查常见漏洞（重入、访问控制、tx.origin、未检查低级调用、整数溢出/unchecked、随机数、预言机、签名重放、DoS、升级初始化/存储布局、输入校验），给出风险与修复方向。Use when reviewing Solidity code for security, user says "安全检查 / 安全评审 / 有没有漏洞 / 审一下合约 / security review", or before finishing a lesson contract.
---

# Solidity 安全检查清单

写/评审 Solidity 合约时按清单逐项排查常见漏洞。对应 8.2「常见安全漏洞与防御」与 SWC 常见审计项。**只评审提示、不直接替用户改代码**（用户明确说「帮我修这个 bug」再改）；给出「漏洞 → 怎么被利用 → 修复方向」。

## 触发时机

- 评审用户的 `MyVersion.sol` / 项目合约（可与 `solidity-code-review` 一起用）
- 用户问「有没有安全漏洞」「安全检查」「审一下」
- 合约要收钱、转账、升级、权限控制时

## 检查清单（逐项过，命中才报）

1. **重入（Reentrancy）**
   - 外部调用（`call{value:...}`、`transfer`、interface 调用）是否在状态更新**之前** → 违反 CEI
   - 关键外部函数是否加 `nonReentrant`（OZ `ReentrancyGuard`）
   - 跨函数重入 / 只读重入是否考虑
2. **访问控制**
   - 敏感函数（`mint`、`upgrade`、`withdraw`、`pause`、`setOwner` 等）是否 `onlyOwner` / 角色校验
   - **禁止 `tx.origin` 做权限**，用 `msg.sender`
   - 所有权转移/放弃是否安全；未初始化 owner
3. **低级调用**
   - `call` / `delegatecall` / `staticcall` 是否检查 `success`（失败不自动 revert）
   - `.transfer()` / `.send()` 只有 2300 gas，收款方是合约时可能失败；改用 `call{value:...}("")` + `require(success)`
   - `delegatecall` 目标是否可信（不可信 = 任意代码执行）
4. **整数溢出 / unchecked**
   - 0.8 默认检查，无需 SafeMath
   - `unchecked` 是否只放在确定不会溢出的地方（循环计数器）；**余额/金额减法绝不能放**
   - 大类型转小类型（`uint256` → `uint8`）是否 `require` 范围检查
5. **随机数**
   - `block.timestamp` / `block.number` / `blockhash` / `block.prevrandao` / `msg.sender` 做安全随机 = 可被矿工/调用者预测操纵
   - 替代：commit-reveal（哈希承诺先藏后亮）或 Chainlink VRF
6. **预言机 / 价格**
   - 是否用 DEX 瞬时现货价（可被闪电贷操纵）→ 用 TWAP / 多源 / 带校验
7. **签名重放**
   - `ecrecover` 后是否校验返回非 0、地址匹配
   - 签名是否含 `nonce`（防重复）+ `chainid`（防跨链重放），推荐 EIP-712
8. **DoS / 拒绝服务**
   - 合约内循环外部调用转账给不受控地址（有人 `receive` revert 就整批失败）→ 拉取模式（记账自领）
   - 用户可控长数组循环 → 限制长度 / 分页 / `startIndex` 分批
   - `require(success)` 卡死整笔
9. **升级合约安全**
   - `upgrade` / `_authorizeUpgrade` 是否有权限控制
   - `initialize` 是否只能调一次（`initialized` 标志），防未初始化抢权
   - 代理与实现合约 storage 布局是否对齐（slot 顺序/类型不改）；实现地址是否放 EIP-1967 特殊槽
   - 构造函数不能初始化代理状态（写的是实现合约自己的 storage）
10. **输入校验 / 业务边界**
    - 零地址 `address(0)`、金额 > 0、数组长度一致、重复操作（重复添加/领取/提交）
    - `safeTransfer`/ERC20 返回值检查（非标准 token）
11. **事件与日志**
    - 关键状态变化是否发事件（审计）；事件参数正确

## 红线

- **不直接修改用户代码**（除非用户明确要求修）；每次给 `file:line` + 怎么被利用 + 修复方向（可给签名/伪代码方向，不贴整段答案）
- **不夸大**：没把握的标「需确认」，别把风格问题说成漏洞
- 每条标【业务】【坑】【面】；涉及 Gas 的优化建议走 `solidity-gas-optimize`；需要实测走 `solidity-gas-compare`
- 输出按严重程度排序：必须先修的 → 建议修的 → 提示项；末尾简短肯定做对的部分

## 输出格式（评审时）

- 结论：通过 / 需修改（几处必须改）
- **必须改**：`file:line` + 问题 + 利用场景 + 修复方向
- **建议改** / **提示**
- **安全检查清单对照表**：逐项 → 通过 / 命中 / N/A
