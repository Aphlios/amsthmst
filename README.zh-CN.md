# amsthmst

[English](README.md) · [MIT](LICENSE)

为 Typst 0.15+ 提供 LaTeX `amsthm` 风格的定理和证明，无需其他包。

将本仓库复制到 `packages/local/amsthmst/0.1.0/`，把以下内容保存为 `main.typ`。

```typst
#import "@local/amsthmst:0.1.0": *
#show: amsthmst

#theorem(name: [定理])[两个偶数之和仍是偶数。] <sum>
#proof[@sum 的证明][设这两个数为 $2a$ 和 $2b$，则它们的和为 $2(a+b)$。]
```

```sh
typst compile --package-path packages main.typ
```

## 模板作者

[编号](docs/api.zh-CN.md#编号) · [自定义环境](docs/api.zh-CN.md#模板作者) · [证明](docs/api.zh-CN.md#证明)
