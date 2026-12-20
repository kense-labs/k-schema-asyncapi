# 有限域契约验证

- 实现提交 `8c2065536b97e46925f584654cdc76b0f4fecf15`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为AsyncAPI 异步通道规格解析，校验 asyncapi 版本 (2.x/3.x)、channel 通道名、publish/subscribe 方向与消息载荷引用。
- [独立判据及枚举](model.k) 生成 36 个观察值，期望为真的有 4 个，为假的有 32 个。
- 输入边界为覆盖版本校验、合法/非法方向、空消息名与多通道列表共 32 组样本。
- 契约文件 SHA-256 为 `bae319231fbc642349c9e3ac364b268eb0ad760295fb1db74505e321fa4bd29b`。

## 结果

```text
states: 71 generated, 36 distinct, 0 left on queue, depth 2
actions (times enabled): Done=35 Evaluate=35
VERDICT: PASS
states: 73 generated, 37 distinct, 0 left on queue, depth 2
actions (times enabled): Done=36 Evaluate=36
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if dir != "publish" && dir != "subscribe" {` 改为 `if dir == "never_dir" {` 后，第 11 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
