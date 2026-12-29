# amsthmst

[中文说明](README.zh-CN.md) · [Quick start](#quick-start) · [Numbering](#numbering) · [API reference](docs/api.md)

Theorems and proofs for **Typst 0.15+** in the style of LaTeX’s `amsthm`. Long titles wrap, statements can span columns and pages, and references use Typst’s native labels. No other packages are required.

[![Definition, theorem and proof ending with a displayed equation](docs/preview.png)](#quick-start)

## Quick start

Save the example as `main.typ`. In an existing paper, place the show rule after your document template.

To test from source, copy this repository to `packages/preview/amsthmst/0.1.0/` in your project and run `typst compile --package-path packages main.typ`.

```typst
#import "@preview/amsthmst:0.1.0": *
#show: amsthmst.with(shared: true)

#definition[An integer is _even_ if it equals $2k$ for some integer $k$.] <def:even>
#theorem[Closure under addition][If $m$ and $n$ are even, so is $m + n$.]
#proof[By @def:even, write $m = 2a$ and $n = 2b$ for integers $a$ and $b$. Then
  $ m + n = 2a + 2b = 2(a + b). #qedhere $
]
```

In the **Typst web app**, put `lib.typ`, `src/` and `LICENSE` in an `amsthmst/` folder beside `main.typ`. Replace the import with `#import "amsthmst/lib.typ": *`.

## Environments

| Style | Environments | Heading | Body |
| --- | --- | --- | --- |
| `plain` | `theorem`, `lemma`, `proposition`, `corollary` | Bold | Italic |
| `definition` | `definition`, `assumption`, `example` | Bold | Upright |
| `remark` | `remark` | Italic | Upright |

Write `#lemma[body]` or `#lemma[title][body]`. Add `<lem:sum>` after the last bracket and cite it with `@lem:sum`.

A `#proof[...]` ends with an open square. Place `#qedhere` inside the final display equation to move the square onto that line, or use `#proof(qed: none)[...]` to omit it.

Use `#restate(<lem:sum>)` to repeat a statement with its original number. To [defer proofs to an appendix](docs/api.md#restatements-and-deferred-proofs), write `#defer-proof(<lem:sum>)[...]` and later call `#print-proofs(restate: true)`.

## Numbering

| Show rule | First definition and theorem |
| --- | --- |
| `#show: amsthmst` | Definition 1, Theorem 1 |
| `#show: amsthmst.with(shared: true)` | Definition 1, Theorem 2 |
| `#show: amsthmst.with(shared: true, within: 1)` | Definition 1.1, Theorem 1.2 in section 1 |

To number by section, add `#set heading(numbering: "1.1")` and start a section with `= Integers`. An unnumbered `#remark(numbering: none)[...]` leaves the counter unchanged.

## Template authors

Use `#let claim = new-theorem("claim", [Claim], group: "theorem")` to define a Claim environment that shares the theorem counter. To number examples separately, use `#show: amsthmst.with(shared: true, groups: (example: "example"))`.

See [custom styles](docs/api.md#template-authors) and the [18 conference and journal templates](https://github.com/Aphlios/ML-conference-template-Typst) for working examples.

<details>
<summary>Examples and local checks</summary>

From the repository root, run `typst compile --root . examples/article.typ article.pdf`. Try `examples/custom.typ` for custom styles and appendix numbering.

Run [the tests](docs/api.md#examples-and-checks) with `python3 tests/run.py` (Python 3.11+ and the Typst CLI).

</details>

[MIT License](LICENSE)
