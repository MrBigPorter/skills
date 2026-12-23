---
name: solidity-gas-compare
description: 对同一行为写朴素版与优化版 Solidity 实现，用 Foundry 实测 Gas，计算差值与百分比，并写入 Gas 对比.md 与相关面试题卡。Use when the user says Gas 对比、哪个省 gas、优化一下、实测 gas、gas report、gas optimization.
---

# Solidity Gas 对比与优化

把「朴素写法 vs 优化写法」变成可复现的实测记录。**禁止估算代替实测**，也不为了省一点点 Gas 牺牲可读性或安全。

## 流程

1. **确认对比点**
   - 读当前课 `TASK.md`、根目录 `Gas 对比.md` 的阶段清单和已有记录，避免重复；确认本课是否有可对比写法（没有则在 `Gas 对比.md` 记录 N/A 及原因）。
   - 明确两个版本必须对外行为一致（返回值、状态变化、revert 条件）。
2. **写两个实现**
   - 不改用户主合约 `MyVersion.sol` 来做对照；在 `test/lessonX/MyVersion.t.sol` 里加对照合约（如 `NaiveAccumulator`）或在任务允许的示例合约中保留。
   - 优化版仅在任务要求/教学范围内（如 `calldata`、缓存 length、缓存 storage 变量、storage 打包、swap & pop）。
3. **行为一致性断言**
   - 对两版跑相同输入（含空、单元素、多元素、边界）断言结果相同；必要时 fuzz 对比。
   - 若一版回滚，另一版也应按预期回滚。
4. **实测**
   - 先看 `foundry.toml` 的 solc 版本与 optimizer 设置并记录（如 Solc 0.8.38、`optimizer=false`）。
   - `forge test --match-path test/lessonX/MyVersion.t.sol --gas-report` 取函数级 Min/Avg/Median/Max。
   - `forge test --match-test <testName> -vvvv` 看具体调用 trace 的 gas（更接近真实调用成本，避免 `gasleft()` 混入调用方 ABI 编码开销）。
   - 同一输入、同一部署状态、同一编译设置下比较；注意冷读/暖读、冷写/脏槽、事件/log 开销。
   - 需要时多跑几轮或多元素数（如 10 元素 vs 100 元素）看趋势。
5. **计算并下结论**
   - 差值 = 优化 − 朴素；百分比 = 差值 / 朴素。
   - 判断是否值得优化：收益大小 vs 可读性、代码体积、升级存储布局、安全风险；小到不值得要写明「不值得」。
6. **写记录**
   - 按 `Gas 对比.md` 模板追加到对应阶段/课程下：知识点/函数、标签、朴素写法 gas、优化写法 gas、差值/百分比、优化原理（生活类比）、代价/副作用、测量方式、是否值得优化。
   - 结论有面试价值的，在 `面试题库.md` 追加一张 Gas 优化题卡（生活类比 → 原理 → 实测差值 → 代价/何时不值得）。
   - 形成通用取舍的，在根目录 `决策速查.md` 加/更新一行并链接依据。
7. **收尾**
   - 若勾选/修改了课 `TASK.md`，运行 `node scripts/task-status.mjs` 与 `--check`，更新 `学习日志.md`，回复末尾附「进度更新」。

## 注意

- 不要把 `--gas-report` 中 fuzz 大量调用拉低的 Avg 当单次成本；看 Min/Max/Median 或 trace。
- 不要用 `gasleft()` 差值直接对比不同函数而忽略 calldata 编码、部署成本、slot 暖冷状态。
- 没有真实测量数据时不得填数字；先测再写。
