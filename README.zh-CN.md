# amsthmst

[English](README.md)

面向 Typst 论文的定理与证明包，排版参考 LaTeX 的 `amsthm`。运行时不依赖第三方包，长标题可换行，正文可跨栏、跨页，支持原生标签和交叉引用。

## 快速开始

本地开发版为 0.1.0，支持 Typst 0.15.0 及以上版本。把 `lib.typ`、`src/` 和 `LICENSE` 一起放进论文的 `amsthmst/` 目录。在文档模板的 show 规则之后启用定理排版。

```typst
#import "amsthmst/lib.typ": *
#set heading(numbering: "1.1")
#show: amsthmst.with(shared: true, within: 1)

= 整数
#definition(name: [定义])[偶数][能被二整除的整数。] <def:even>
#theorem(name: [定理])[加法封闭性][两个偶数之和仍为偶数。] <thm:sum>
#proof(title: [证明])[由 @def:even，两个数可写成 $2a$ 和 $2b$。于是
  $ 2a + 2b = 2(a+b). #qedhere $
]
两次使用 @thm:sum 即可处理三个偶数。
```

中文排版需有可用的中文字体。若要为全文统一改名，可以写
`#let theorem = theorem.with(name: [定理])`，并通过
`proof: (title: [证明], punctuation: [。])` 设置证明标题。

## 编号

| 用法 | 结果 |
| --- | --- |
| `#show: amsthmst` | 默认全文独立编号，Theorem 1 和 Lemma 1 |
| `#show: amsthmst.with(shared: true)` | 全文共享，Theorem 1 和 Lemma 2 |
| `#show: amsthmst.with(shared: true, within: 1)` | 按节共享，第一节从 1.1 开始，第二节从 2.1 开始 |
| `#show: amsthmst.with(shared: true, groups: (example: "example"))` | Example 单独编号，其余环境共享 |
| `#remark(numbering: none)[...]` | 这条注记无编号，不占用序号 |

`within: 2` 按小节重置。分节编号需要启用标题编号，未编号标题不触发重置，第一个带编号标题之前使用前缀 `0.`。附录中重置标题计数并将标题编号切换为 `"A.1"`，定理会跟随切换。参见 [自定义环境与附录](examples/custom.typ)。

## 排版和证明

- `theorem`、`lemma`、`proposition`、`corollary` 默认使用 `plain` 样式，粗体标题、斜体正文。
- `definition`、`assumption`、`example` 使用 `definition` 样式，粗体标题、正体正文。
- `remark` 使用斜体标题、正体正文。每种环境都接受 `[正文]` 和 `[附加标题][正文]` 两种写法。
- `#proof[证明正文]` 默认在末尾加空心方块。用 `qed: none` 隐藏，或用 `qed: [■]` 改为实心。短证明可用 `breakable: false` 保持同页。
- `#qedhere` 直接放在最后一个独立公式内，紧靠结束的美元符号。带标记的公式保留自身编号和标签，整体不跨页。空间不足时，证毕符号移到下一行右侧。

## 模板作者

在模板自己的 `lib.typ` 中调用公共 API。可用 `new-theorem("claim", [断言], group: "theorem")` 创建与定理共享编号的环境。通过 `base-styles` 定义或替换样式，再用 `styles` 将环境名映射到样式。可组合的样式字典有 `plain-style`、`definition-style` 和 `remark-style`。具体参数见[英文接口说明](README.md#template-authors)。

定理使用独立种类的原生 figure 锚点，不参与普通插图和表格计数。需要手动收集插图时，用 `figure.where(kind: image)` 限定范围。

## 本地验证

```sh
typst compile --root . examples/article.typ article.pdf
typst compile --root . examples/custom.typ custom.pdf
python3 tests/run.py
```

测试脚本需要 Python 3.11+，会在临时目录中以 `@local` 导入包。使用 `--templates /path/to/ML-conference-template-Typst` 可验证[模板仓库](https://github.com/Aphlios/ML-conference-template-Typst)中已接入 amsthmst 的全部模板。模板配置由各模板维护。

[MIT 许可证](LICENSE)
