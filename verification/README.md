# 有限域契约验证

- 实现提交 `2ac0ae585dddf8215a6cfa5244527a4bce0a8a06`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为逐条消费带换行的 CRI 文本记录，解析 RFC3339 时间，按 stdout 和 stderr 独立拼接 P 与 F 消息。输出不含记录换行，时间取当前记录，支持空消息、二进制正文、部分输入和文件结束检查。每个流最多缓存 1 MiB，由调用方持有缓冲。未处理扩展标签、轮转、日志跟随或真实运行时连接。
- [独立判据及枚举](model.k) 生成 720 个观察值，期望为真的有 30 个，为假的有 690 个。
- 输入边界为三种流、三种标签、两种日期、五个容量、四种正文长度和两类记录边界。核对消耗长度、分流、独立缓冲及错误隔离。另测文件小块读取、交错、空片段、空值和清理。未覆盖任意编码、所有时区和真实容器进程。
- 契约文件 SHA-256 为 `b2c99ac8e9b3082b88a051dbdfed78d4cca9916eb3748f7171beed3161f032c2`。

## 结果

```text
states: 1439 generated, 720 distinct, 0 left on queue, depth 2
actions (times enabled): Done=719 Evaluate=719
VERDICT: PASS
states: 1441 generated, 721 distinct, 0 left on queue, depth 2
actions (times enabled): Done=720 Evaluate=720
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `buffered + body.len > limit` 改为 `buffered + body.len >= limit` 后，第 59 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
