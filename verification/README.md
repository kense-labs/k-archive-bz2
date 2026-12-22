# 有限域契约验证

- 实现提交 `41c9b33a3dd246d1fdfa534aa28248833d0cb6ed`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为BZip2 流头 (BZh1..9)、块魔数 (0x314159265359) 校验与 RLE1 行程展开器，严格执行输出字节预算上限。
- [独立判据及枚举](model.k) 生成 33 个观察值，期望为真的有 11 个，为假的有 22 个。
- 输入边界为覆盖合法/非法块级别 0..9、块魔数完整性、RLE1 重复计数展开与解压预算超限共 32 组样本。
- 契约文件 SHA-256 为 `83b8f58424f32d9d65cfa7b15c2b38444ade9c7f251d5c06e179f9ff83b67d12`。

## 结果

```text
states: 65 generated, 33 distinct, 0 left on queue, depth 2
actions (times enabled): Done=32 Evaluate=32
VERDICT: PASS
states: 67 generated, 34 distinct, 0 left on queue, depth 2
actions (times enabled): Done=33 Evaluate=33
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if out_len + rep > cap {` 改为 `if out_len + rep > cap + 1024 {` 后，第 20 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
