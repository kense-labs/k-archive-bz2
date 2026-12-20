# k-archive-bz2

K0290 · 块排序压缩 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

BZip2 流头 (BZh1..9)、块魔数 (0x314159265359) 校验与 RLE1 行程展开器，严格执行输出字节预算上限。

## 架构与安装

根门面 [`archive_bz2.k`](archive_bz2.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import archive_bz2;`：

```sh
k add kense-labs/k-archive-bz2 --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](archive_bz2.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：覆盖合法/非法块级别 0..9、块魔数完整性、RLE1 重复计数展开与解压预算超限共 32 组样本。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
