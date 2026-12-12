# k-container-logs

K0974 · 日志流拆分 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

逐条消费带换行的 CRI 文本记录，解析 RFC3339 时间，按 stdout 和 stderr 独立拼接 P 与 F 消息。输出不含记录换行，时间取当前记录，支持空消息、二进制正文、部分输入和文件结束检查。每个流最多缓存 1 MiB，由调用方持有缓冲。未处理扩展标签、轮转、日志跟随或真实运行时连接。

## 使用与验证

在消费项目运行 `k add kense-labs/k-container-logs` 和 `k lock`，然后在源码中使用 `import container_logs;`。

[实现](container_logs.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

三种流、三种标签、两种日期、五个容量、四种正文长度和两类记录边界。核对消耗长度、分流、独立缓冲及错误隔离。另测文件小块读取、交错、空片段、空值和清理。未覆盖任意编码、所有时区和真实容器进程。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
