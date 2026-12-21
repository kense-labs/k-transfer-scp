# 有限域契约验证

- 实现提交 `4d37efead9fa7c99a69fe99d07925bc2e680a3bc`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为SCP 协议头解析与安全防注入（CVE-2019-6111）：校验 C<octal> <size> <basename>，严禁路径分隔符与 .. 遍历，校验字节一致。
- [独立判据及枚举](model.k) 生成 20 个观察值，期望为真的有 2 个，为假的有 18 个。
- 输入边界为合法 SCP 协议头、八进制权限位、非法文件名注入及实际载荷字节不符组合。
- 契约文件 SHA-256 为 `85fdd7042beebde410f179bed21b41b47c1b256109ce85027fbfdf2c35b23dad`。

## 结果

```text
states: 39 generated, 20 distinct, 0 left on queue, depth 2
actions (times enabled): Done=19 Evaluate=19
VERDICT: PASS
states: 41 generated, 21 distinct, 0 left on queue, depth 2
actions (times enabled): Done=20 Evaluate=20
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `size != payload_len` 改为 `size < payload_len` 后，第 4 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
