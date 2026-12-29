# amsthmst 用法与参数

[快速开始](../README.zh-CN.md) · [English](api.md)

若要随论文一起分发，把 `lib.typ`、`src/` 和 `LICENSE` 放进论文项目的 `amsthmst/` 目录，将示例中的 `"@preview/amsthmst:0.1.0"` 换成 `"amsthmst/lib.typ"`。定理的 show 规则写在文档模板的 show 规则之后。

## 定理环境

写作 `#lemma[正文]`、`#lemma[标题][正文]` 或 `#lemma(note: [标题])[正文]`。在最后一个方括号后加标签，用 `@标签` 引用，也可在正文中提前引用。

| 默认样式 | 环境 | 标题 | 正文 |
| --- | --- | --- | --- |
| `plain` | `theorem`、`lemma`、`proposition`、`corollary` | 粗体 | 斜体 |
| `definition` | `definition`、`assumption`、`example` | 粗体 | 正体 |
| `remark` | `remark` | 斜体 | 正体 |

长标题可换行。定理和证明默认可跨栏、跨页。给短定理或短证明设置 `breakable: false` 可避免拆分。

## 编号

`#show: amsthmst` 默认让各环境在全文独立编号。下例按节共享编号，依次得到“定义 1.1”和“引理 1.2”。

```typst
#import "@preview/amsthmst:0.1.0": *
#set heading(numbering: "1.1")
#show: amsthmst.with(shared: true, within: 1)

= 整数
#definition(name: [定义])[能被二整除的整数称为偶数。] <even>
#lemma(name: [引理])[任意整数的两倍都是偶数。]
#proof(title: [证明])[由 @even 直接可得。]
```

以下参数可在 `amsthmst.with(...)` 中组合使用。

| 参数 | 作用 |
| --- | --- |
| `shared: true` | 各环境默认共用 `theorem` 计数器。 |
| `groups: (lemma: "theorem")` | 按环境指定计数器，优先于 `shared`。 |
| `within: 1` 或 `within: 2` | 按节或小节重置。默认值为 `none`。 |
| `numbering: "I"` | 用编号模式或函数设置序号格式。默认值为 `"1"`。 |
| `section-numbering: "A.1"` | 覆盖从章节标题继承的编号前缀。 |
| `above`、`below` | 段前、段后间距，默认均为 `1em`。 |
| `base-styles`、`styles` | 定义命名样式，并为各环境指定样式。 |
| `proof` | 以字典设置证明的默认参数。 |

若只让 Example 单独编号，使用 `shared: true, groups: (example: "example")`。计数器在不同作用域之间延续。未编号的标题不触发重置。启用分节编号后，第一个带编号的标题之前使用前缀 `0.`。

附录中先写 `#counter(heading).update(0)`，再写 `#set heading(numbering: "A.1")`。设置 `within: 1` 时，附录 A 的第一条定理编号为 A.1。

单条定理可覆盖 `name`、`group`、`within`、`numbering`、`style`、`above`、`below` 和 `breakable`。其中 `name` 也用于交叉引用。`#remark(numbering: none)[...]` 不占用序号，也不能按编号引用。

## 证明

用 `#proof[正文]` 或 `#proof[标题][正文]`。设 `title: none` 隐藏标题，`qed: none` 隐藏默认空心方块 `qed-square`，`qed: [■]` 改用实心方块。还可设置 `format-head`、`punctuation`、`head-gap`、`indent`、`above`、`below` 和 `breakable`。

证明以独立公式结束时，写成 `#proof[于是 $ 2a + 2b = 2(a+b). #qedhere $]`。公式保留自身编号和标签，整体不跨页。空间不足时，方块移至下一行右侧。

## 定理重述与延迟证明

在同一文档中，用 `#restate(<标签>)` 重述带标签的定理、引理或 `new-theorem` 创建的自定义环境。重述会保留原来的名称、编号、附加标题、正文和样式，不消耗新编号。`@标签` 仍然指向原文。

如果希望在源文件里把证明写在定理旁边，在排版时将证明移到附录，可在定理后使用 `#defer-proof`。

```typst
#import "@preview/amsthmst:0.1.0": *
#show: amsthmst.with(proof: (title: [证明],))

#lemma(name: [引理])[倍数][任意整数的两倍都是偶数。] <double>
#defer-proof(<double>)[@double 的证明][对任意整数 $k$，$2k$ 是偶数。]
#theorem(name: [定理])[两个偶数的和仍是偶数。] <sum>
#defer-proof(<sum>)[设 $m=2a$，$n=2b$。由 @double 可得
  $ m+n = 2(a+b). #qedhere $
]

= 附录
#print-proofs(<double>)
#print-proofs(restate: true)
```

第一处输出“引理 1 的证明”。第二处重述“定理 1”，紧接着输出证明。

- `#print-proofs()` 按声明顺序输出全部待排证明。用 `#print-proofs(<b>, <a>)` 指定顺序，其余证明留到下次调用。每份证明只输出一次，未输出的证明不会出现在文档中。
- `restate: true` 会在证明前重述对应定理。只要定理时，单独写 `#restate(<sum>)` 即可。
- `defer-proof` 支持 `proof` 的标题、间距、证毕符号等参数。自定义标题和声明处的证明设置会保留。未指定标题时，单独输出的证明默认以 `Proof of Theorem 1` 等带链接的标题开头。无编号定理使用普通的证明标题。

定理中的常规带标签公式可随正文重述，引用仍指向原公式。Typst 会在重述位置重新求值上下文内容。建议把状态更新和动态生成的标签放在重述正文之外。

参见[完整附录示例](../examples/appendix.typ)。

## 模板作者

`new-theorem(key, name, ..options)` 接受固定的环境标识、显示名和定理参数。下例让“断言”与“定理”共享编号，并修改标题标点。中文排版需要可用的中文字体。

```typst
#import "@preview/amsthmst:0.1.0" as thm
#let theorem = thm.theorem.with(name: [定理])
#let claim = thm.new-theorem("claim", [断言], group: "theorem", style: "custom")
#show: thm.amsthmst.with(
  base-styles: (custom: thm.definition-style + (punctuation: [。],)),
  styles: (assumption: "custom"),
  proof: (title: [证明], punctuation: [。]),
)
#theorem[实数的平方非负。] <square>
#claim[由 @square，对任意实数 $x$ 都有 $1 + x^2 >= 1$。]
```

从 `plain-style`、`definition-style` 或 `remark-style` 创建样式。`format-note` 接收带括号的附加标题，`format-head` 处理含标点的整个标题，`format-body` 处理正文。用 `punctuation`、`head-gap` 和 `indent` 调整标点、标题后间距和缩进。

定理使用独立种类的非浮动 figure 锚点，不占用插图或表格的序号。只查询插图时，使用 `figure.where(kind: image)`。

## 示例与测试

在仓库根目录执行以下命令。测试脚本需要 Python 3.11+ 和 Typst 命令行工具。

```sh
typst compile --root . examples/article.typ article.pdf
typst compile --root . examples/custom.typ custom.pdf
typst compile --root . examples/appendix.typ appendix.pdf
python3 tests/run.py
```

添加 `--checker /path/to/typst-package-check` 可离线检查包，添加 `--templates /path/to/ML-conference-template-Typst` 可验证[模板仓库](https://github.com/Aphlios/ML-conference-template-Typst)的临时副本。
