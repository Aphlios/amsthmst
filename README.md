# amsthmst

[中文](README.zh-CN.md) · [MIT](LICENSE)

Theorems and proofs for Typst 0.15+ in the style of LaTeX’s `amsthm`. No dependencies.

Copy this repository to `packages/local/amsthmst/0.1.0/` and save the following as `main.typ`.

```typst
#import "@local/amsthmst:0.1.0": *
#show: amsthmst

#theorem[The sum of two even integers is even.] <sum>
#proof[Proof of @sum][For integers $a$ and $b$, $2a+2b=2(a+b)$.]
```

```sh
typst compile --package-path packages main.typ
```

## Template authors

[Numbering](docs/api.md#numbering) · [Custom environments](docs/api.md#template-authors) · [Proofs](docs/api.md#proofs)
