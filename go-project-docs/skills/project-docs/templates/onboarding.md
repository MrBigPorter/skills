# 新人上手与交接

> 阶段：开发 | 最后更新：<YYYY-MM-DD> | 关联：[../README.md](../README.md)、[docs/README.md](README.md)

## 一、30 分钟跑通

1. **装环境**：`<语言版本、包管理、容器、其他工具>`；见 `environment.md`。
2. **起依赖并初始化**：
   ```bash
   <最小启动命令>
   ```
3. **启动应用**：`<启动命令>`。
4. **验证**：`<健康检查地址/命令>`；`<一个最简业务请求或页面>`。
5. **跑测试**：
   ```bash
   <测试命令>
   ```
   `<测试库隔离红线，若有>`
6. **可选链路**：`<队列/worker/外部服务怎么起>`。

## 二、必读顺序

1. `README.md` → `docs/README.md`
2. `architecture.md`、`database.md`
3. `environment.md`、`testing.md`
4. 接口文档 / 生成文档
5. 按任务读：`production.md`、`release.md`、`incident-response.md`、`maintenance.md`
6. 历史记录：踩坑记录、演练、报告

| 你要做什么 | 先看 |
|---|---|
| 改代码 / 加功能 | README 目录结构、开发流程与反查清单 |
| 部署 / 发布 | `deploy/README.md`、`release.md` |
| 排障 / 处理告警 | `runbook.md`、`incident-response.md`、`ops-cheatsheet.md` |
| 日常运维 | `maintenance.md`、`observability.md` |

## 三、交接清单

- [ ] 仓库权限与 CI / 发布变量
- [ ] CI Secrets 名称与托管位置（值不在仓库）
- [ ] 服务器访问方式、部署目录、代理配置
- [ ] 密钥位置与权限
- [ ] 外部服务：对象存储、邮件、第三方账号
- [ ] 已知边界与已接受的风险
- [ ] 已知待办：`<...>`
