# Solidity 练习代码评审清单

对照 `TASK.md` 逐项检查；只报告真实问题，不把个人风格当 bug。

## 1. 需求与接口

- 合约名、函数名、参数顺序、返回类型是否与 `TASK.md` 完全一致（拼写错误如 `updateMessae`、`getTotal` vs `getSum`）。
- 任务要求的每个函数/状态变量是否都存在。
- `pragma solidity ^0.8.0;` 与 SPDX `MIT` 是否存在。
- 是否按任务要求拆成独立 `contract`（多个合约可同文件，但不要合成一个）；`constructor` 是否只放在需要初始化的合约里。

## 2. 可见性与函数修饰

- `constructor` 拼写与写法正确（不是 `function Constructor`）。
- 只读函数是否标 `view`；只使用参数、不读状态的函数是否标 `pure`。
- 读状态的函数没有误标 `pure`；写状态的函数没有误标 `view/pure`。
- `external` 函数是否在合约内部被直接调用（需要 `this.f()`；若内部也要调则用 `public`）。
- 引用类型返回值是否写了 `returns (string memory)` / `returns (uint256[] memory)` 等数据位置。
- 命名的返回值变量是否被误当成数据位置（如 `returns (bool momery)` 多余，应 `returns (bool)`）。

## 3. 类型与运算

- `uint`/`int` 默认 256 位理解正确；`address` 与 `address payable` 使用正确（`msg.sender` 在 0.8 是 `address`）。
- `bool`、`bytes32`、`string`、`bytes` 不混用；哈希返回 `bytes32`。
- 多返回值写法正确：`returns (uint256 a, uint256 b)` + `return (x, y)`；单返回不要写多余逗号/括号。
- 数值比较：`uint` 的 `x <= 0` 等价于 `x == 0`（可以指出更清晰写法）。
- 有符号/无符号、收窄转换是否有意为之。

## 4. 数据位置

- 状态变量默认 `storage`，函数内不要给状态变量写数据位置。
- 外部只读数组/字符串参数优先 `calldata`（若任务指定 `memory` 按任务）；需要修改或返回新数组用 `memory`。
- 局部引用变量用 `storage` 指针会改链上状态，是否本意。
- `mapping` 只能在 `storage`，不能作函数参数或返回值。
- 返回引用类型必须 `memory`（或 storage 指针，按任务）。

## 5. 边界与算术

- 0、1、空数组、空字符串、`type(uint256).max` 边界。
- 0 再减 / 最大值加 1：0.8 自动回滚 `Panic(0x11)`；若任务要求「不回滚并返回 false」则不能用 `require`。
- 除法/取模除数为 0：`Panic(0x12)`。
- `unchecked` 是否被滥用（任务要求使用 0.8 检查时不得用）。
- 数组下标越界：`Panic(0x32)`；`pop()` 空数组回滚。
- 循环条件是否可因数组长度变化而越界/死循环。

## 6. 权限与身份

- `owner = msg.sender` 是否在 `constructor` 中设置（部署者）。
- 权限检查使用 `msg.sender == owner`（不是 `tx.origin`，不是参数传入的地址）。
- `msg.sender` 是直接调用者；构造函数里才是部署者。
- 需要已投票/已操作防重时，`mapping(address => bool)` 是否正确检查与写入。
- 权限检查与状态检查的顺序、错误信息是否清晰（`require(cond, "reason")`）。

## 7. 状态顺序与安全

- Checks-Effects-Interactions：外部调用前先更新状态（阶段 2 起重点查）。
- 防重标记是否在业务动作前后都正确更新（重复调用会回滚）。
- 若任务要求「失败但不回滚」，是否误用 `require` 导致整笔回滚。
- 状态变量是否相邻且可打包（如 `address` 20 字节 + `bool` 1 字节同槽）——只作建议，不是必改。
- 无外部调用/无资金流时，攻击面可标 N/A，不要硬套。

## 8. 循环与 Gas（若本课涉及）

- 循环里是否反复读写 storage；能否缓存 `length`、缓存累加器到本地变量、循环外写一次。
- 循环里 `delete`/`pop`/`push` 导致下标漂移或 `len` 失效。
- 无界循环的 DoS 风险（阶段 2 安全课深入）。
- 外部只读参数是否用 `calldata`。

## 9. 映射 / 数组 / 结构体选型

- 单一值（如 owner）用 `address`，不要用 mapping；按地址记录用 `mapping(address => ...)`。
- `public` 状态变量自动 getter：数组 getter 需要下标，mapping getter 需要 key。
- 定长数组不能增删；动态 storage 数组才有 `push/pop`；memory 数组没有 `push/pop`。
- `delete arr[i]` 置零长度不变；缩短数组用 `pop` 或 swap & pop。
- 删除时保序 O(n) vs swap & pop O(1) 的取舍是否符合任务。

## 10. 输出前自查

- 每个「必须改」都能对应到 `TASK.md` 的某条需求/验收标准或真实 bug（编译失败、回滚错误、权限漏洞、状态错误）。
- 不把「可以更省 Gas 的小技巧」列为必须改；放建议改并注明「后面课再优化」。
- 不泄漏完整答案：给方向或局部签名，让用户自己补全。
