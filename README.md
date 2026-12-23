# skills

Claude Code 插件仓库：把常用的 Solidity 开发 skills 独立出来，所有项目共用。

## 包含的 skills

| skill | 用途 |
|---|---|
| `solidity-code-review` | 对照任务卡评审闭卷写的合约代码 |
| `solidity-debug` | 排查 Remix / Foundry 报错与状态异常 |
| `solidity-gas-compare` | 朴素版 vs 优化版 Gas 实测对比 |
| `solidity-gas-optimize` | 写/评审合约时按清单查 Gas 优化点 |
| `solidity-security-review` | 按安全检查清单排查常见漏洞 |
| `solidity-test-review` | 对照测试维度卡查测试覆盖与质量 |
| `solidity-interview-quiz` | 决策速查 + 闭卷面试自测 |

## 安装

```bash
claude plugin marketplace add MrBigPorter/skills
claude plugin install solidity-skills@porter-skills
```

装完在任意项目里用 `/solidity-skills:<skill名>` 调用，或直接用自然语言让 Claude 触发。

## 本地开发

```bash
claude plugin validate .
claude plugin list
```

改了 skill 后，在会话里运行 `/reload-plugins` 生效；发版时升级 `.claude-plugin/plugin.json` 的 `version`。
