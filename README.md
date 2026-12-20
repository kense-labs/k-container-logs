# k-container-logs

K0974 · 日志流拆分 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

逐条消费带换行的 CRI 文本记录，解析 RFC3339 时间，按 stdout 和 stderr 独立拼接 P 与 F 消息。输出不含记录换行，时间取当前记录，支持空消息、二进制正文、部分输入和文件结束检查。每个流最多缓存 1 MiB，由调用方持有缓冲。未处理扩展标签、轮转、日志跟随或真实运行时连接。

## 架构与安装

根门面 [`container_logs.k`](container_logs.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import container_logs;`：

```sh
k add kense-labs/k-container-logs --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](container_logs.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：三种流、三种标签、两种日期、五个容量、四种正文长度和两类记录边界。核对消耗长度、分流、独立缓冲及错误隔离。另测文件小块读取、交错、空片段、空值和清理。未覆盖任意编码、所有时区和真实容器进程。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
