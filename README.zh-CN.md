# amsthmst

[English](README.md) · [快速开始](#快速开始) · [编号方式](#编号方式) · [用法与参数](docs/api.zh-CN.md)

为 **Typst 0.15+** 提供 LaTeX `amsthm` 风格的定理和证明。长标题自动换行，正文可跨栏、跨页，支持原生标签和交叉引用，无需其他包。

[![定义、定理和以独立公式结尾的证明](docs/preview.zh-CN.png)](#快速开始)

## 快速开始

将下例保存为 `main.typ`。若已使用论文模板，把 `#show: amsthmst.with(...)` 写在模板的 show 规则之后。

从源码测试时，将本仓库复制到论文项目的 `packages/preview/amsthmst/0.1.0/` 目录，运行 `typst compile --package-path packages main.typ`。

```typst
#import "@preview/amsthmst:0.1.0": *
#show: amsthmst.with(shared: true)

#definition(name: [定义])[若整数能写成 $2k$ 的形式，其中 $k$ 为整数，则称它为偶数。] <def:even>
#theorem(name: [定理])[加法封闭性][若 $m$ 和 $n$ 均为偶数，则 $m + n$ 也是偶数。]
#proof[证明][由 @def:even，存在整数 $a$ 和 $b$，使得 $m = 2a$，$n = 2b$。于是
  $ m + n = 2a + 2b = 2(a + b). #qedhere $
]
```

**Typst 网页版**可直接在 `main.typ` 旁创建 `amsthmst/` 目录，放入 `lib.typ`、`src/` 和 `LICENSE`，再将导入语句改为 `#import "amsthmst/lib.typ": *`。

## 定理环境

| 样式 | 环境 | 标题 | 正文 |
| --- | --- | --- | --- |
| `plain` | `theorem`、`lemma`、`proposition`、`corollary` | 粗体 | 斜体 |
| `definition` | `definition`、`assumption`、`example` | 粗体 | 正体 |
| `remark` | `remark` | 斜体 | 正体 |

以引理为例，可写成 `#lemma[正文]` 或 `#lemma[标题][正文]`。在末尾加上 `<lem:sum>`，即可用 `@lem:sum` 引用。`name: [引理]` 会同时修改标题和引用中的名称。

`#proof[正文]` 默认在末尾加空心方块。若证明以独立公式结束，可像上例一样在公式内写 `#qedhere`，让方块与公式同行。用 `#proof(qed: none)[正文]` 隐藏方块。

用 `#restate(<lem:sum>)` 按原编号重述引理。若要[把证明放到附录](docs/api.zh-CN.md#定理重述与延迟证明)，在正文写 `#defer-proof(<lem:sum>)[证明内容]`，在附录用 `#print-proofs(restate: true)` 一并输出引理和证明。

## 编号方式

| 设置 | 依次写一条定义和一条定理 |
| --- | --- |
| `#show: amsthmst` | 各自编号，得到定义 1、定理 1 |
| `#show: amsthmst.with(shared: true)` | 全文共享，得到定义 1、定理 2 |
| `#show: amsthmst.with(shared: true, within: 1)` | 按节共享，第一节得到定义 1.1、定理 1.2 |

按节编号时，先用 `#set heading(numbering: "1.1")` 启用标题编号，再用 `= 整数` 开始第一节。单条注记可写成 `#remark(numbering: none)[正文]`，不占用序号。

## 模板作者

用 `#let claim = new-theorem("claim", [断言], group: "theorem")` 创建与定理共享编号的“断言”环境。若要让例子单独编号、其余环境共享编号，可用 `#show: amsthmst.with(shared: true, groups: (example: "example"))`。

更多用法见[自定义样式](docs/api.zh-CN.md#模板作者)和 [18 套会议与期刊模板](https://github.com/Aphlios/ML-conference-template-Typst)中的实际配置。

<details>
<summary>示例与本地检查</summary>

在仓库根目录运行 `typst compile --root . examples/article.typ article.pdf` 查看论文示例。将输入文件换成 `examples/custom.typ` 可查看自定义样式和附录编号。

安装 Python 3.11+ 和 Typst 命令行工具后，运行 `python3 tests/run.py` 进行[本地测试](docs/api.zh-CN.md#示例与测试)。

</details>

[MIT 许可证](LICENSE)
