# Remix / Foundry 排错速查

## Panic 码（0.8 内置检查）

| 码 | 含义 | 典型场景 |
|---|---|---|
| `0x01` | `assert` 失败 | 内部不变量断言 |
| `0x11` | 算术溢出/下溢 | `uint` 0 再减 1、`type(uint256).max` 再 +1 |
| `0x12` | 除以零 / 取模零 | `a / 0`、`a % 0` |
| `0x21` | 枚举转换越界 | 转成不存在的 enum 值 |
| `0x31` | `pop()` 空数组 | 对长度为 0 的动态数组 `pop()` |
| `0x32` | 数组下标越界 | `arr[i]` 且 `i >= arr.length` |
| `0x41` | 内存分配过大 | 创建超大 memory 数组 |
| `0x51` | 内部函数指针无效 | 零值内部函数变量调用 |

## 常见 revert 原因

- `Error(string)`：由 `require(cond, "msg")` 或 `revert("msg")` 触发，报错里会带原因字符串；看字符串直接定位哪条 `require`。
- 无原因字符串的 revert：可能是 0.8 自动检查（看 Panic 码）、外部调用失败、或 `require` 没写原因。
- `out of gas`：gas 不够或循环过长；先确认不是输入/逻辑问题再谈加 gas。
- `execution reverted` 但 `decoded input` 正常：检查 `VALUE`、`msg.sender`、状态前置条件（已投过/已关闭）。

## Remix 高频操作陷阱

| 现象 | 原因 | 处理 |
|---|---|---|
| 点变量/按钮后票数/状态没变 | 点的是只读 getter（call），没调用写函数 | 在写函数（如 `vote`）输入参数后点 transact |
| `vote` 报参数编码错误 | `bool` 输入框为空或填了 `0`/`1` | 填小写 `true` 或 `false` |
| `bytes32` 参数报 `invalid BytesLike value` | 没写 `0x` 或长度不是 64 位十六进制 | `0x` + 64 hex 字符 |
| `address` 参数报错 | 长度不对或缺少 `0x` | `0x` + 40 hex 字符 |
| `public` 数组 getter 报空字符串 | 没填下标 | 填数组下标，如 `0` |
| 改了代码但行为没变 | 没重新编译或还在往旧部署面板发交易 | 重新编译、重新 Deploy 新地址，确认面板地址一致 |
| 非 payable 函数带 value 回滚 | Remix `VALUE` 框里有残留数值 | 把 `VALUE` 清成 `0` |
| 第二次投票回滚 `you have already voted` | 同一 Account 已投过 | 换顶部 Account；Remix VM 默认有 10 个账户 |
| 看不到其他账户 | Environment 是 MetaMask 等注入钱包，不是 Remix VM | 切换 Environment 到 `Remix VM`，Account 下拉可见 10 个测试账户 |
| 重新部署后状态全是初值 | 新部署 = 全新 storage | 重新执行初始化/投票等操作 |
| 自己地址/`msg.sender` 不对 | Remix 顶部 Account 选错 | 对照交易的 `from` 地址 |

## Remix 与 Foundry 对照

- Remix 交易详情：`transaction cost`（含基础费）、`execution cost`、`decoded input/output`、`logs`；Foundry：`forge test -vvvv` 看 call trace，`--gas-report` 看函数级平均 Gas。
- Remix 的 `call` 是只读 eth_call，不产生状态变化；`transact` 才发交易；Foundry 测试里直接调用合约函数即可改状态，读函数可用 `view` 调用。
- 单步调试：Remix 调试器可看每步 opcode；Foundry 用 `-vvvv` trace 或 `forge test --debug <test>`。
