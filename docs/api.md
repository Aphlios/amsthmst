# amsthmst API

[Quick start](../README.md) · [中文](api.zh-CN.md)

To bundle the package with your manuscript, put `lib.typ`, `src/` and `LICENSE` in an `amsthmst/` folder. Replace `"@preview/amsthmst:0.1.0"` with `"amsthmst/lib.typ"` in the examples. Place the show rule after the document template.

## Statements

Write `#lemma[body]`, `#lemma[title][body]` or `#lemma(note: [title])[body]`. Add a label after the closing bracket and cite it with `@label`. Forward references work.

| Style | Environments | Head | Body |
| --- | --- | --- | --- |
| `plain` | `theorem`, `lemma`, `proposition`, `corollary` | Bold | Italic |
| `definition` | `definition`, `assumption`, `example` | Bold | Upright |
| `remark` | `remark` | Italic | Upright |

Long titles wrap. Statements and proofs can span columns and pages. Pass `breakable: false` to keep a short block together.

## Numbering

`#show: amsthmst` gives each environment its own document-wide counter. To share a counter and reset it in each section, use the following setup.

```typst
#import "@preview/amsthmst:0.1.0": *
#set heading(numbering: "1.1")
#show: amsthmst.with(shared: true, within: 1)

= Integers
#definition[An integer is even if it is a multiple of two.] <even>
#lemma[Twice any integer is even.]
#proof[This follows from @even.]
```

This yields **Definition 1.1** and **Lemma 1.2**. Combine these options in `amsthmst.with(...)`.

| Option | Effect |
| --- | --- |
| `shared: true` | All environments use the `theorem` group by default. |
| `groups: (lemma: "theorem")` | Assign a group by environment key. Overrides `shared`. |
| `within: 1` or `within: 2` | Restart at a numbered section or subsection. Default `none`. |
| `numbering: "I"` | Format the local index with a pattern or function. Default `"1"`. |
| `section-numbering: "A.1"` | Override the prefix inherited from the heading. |
| `above`, `below` | Set vertical spacing. Both default to `1em`. |
| `base-styles`, `styles` | Define styles by name and assign styles to environments. |
| `proof` | Supply a dictionary of proof defaults. |

For a shared sequence with independently numbered examples, use `shared: true, groups: (example: "example")`. Counters continue across scopes. Unnumbered headings never reset them. With `within` enabled, the prefix before the first numbered heading is `0.`.

For appendices, use `#counter(heading).update(0)` followed by `#set heading(numbering: "A.1")`. The first statement in section A then starts at A.1 when using `within: 1`.

On individual statements, override `name` (also used in references), `group`, `within`, `numbering`, `style`, `above`, `below` or `breakable`. An unnumbered `#remark(numbering: none)[...]` consumes no number and cannot be cited by number.

## Proofs

Use `#proof[body]` or `#proof[Proof of @label][body]`. Set `title: none` to omit the head or `qed: none` to hide the default `qed-square`. Other options are `format-head`, `punctuation`, `head-gap`, `indent`, `above`, `below` and `breakable`.

Place `#qedhere` inside the last display equation, as in `#proof[Hence $ 2a + 2b = 2(a+b). #qedhere $]`. The formula keeps its label and number and stays on one page. If space is tight, the mark moves to the right end of the next line.

## Restatements and deferred proofs

Use `#restate(<key>)` anywhere in the same document to repeat a labelled statement, including one made with `new-theorem`. The copy keeps the original name, number, note, body and style. It takes no new number. References to `@key` still lead to the original.

To keep a proof next to its statement in the source and print it in an appendix, put `#defer-proof` after the statement.

```typst
#import "@preview/amsthmst:0.1.0": *
#show: amsthmst

#lemma[Doubling][Twice any integer is even.] <double>
#defer-proof(<double>)[For any integer $k$, the product $2k$ is even.]
#theorem[The sum of two even integers is even.] <sum>
#defer-proof(<sum>)[Write $m=2a$ and $n=2b$. By @double,
  $ m+n = 2(a+b). #qedhere $
]

= Appendix
#print-proofs(<double>)
#print-proofs(restate: true)
```

The first call prints **Proof of Lemma 1**. The second repeats **Theorem 1** and prints its proof.

- `#print-proofs()` prints all pending proofs in declaration order. Pass labels such as `#print-proofs(<b>, <a>)` to choose the order and leave the others pending. Each proof prints once. Unprinted proofs stay out of the document.
- `restate: true` repeats the statement before its proof. Use `#restate(<sum>)` alone when you only want the statement.
- `defer-proof` accepts the same titles and options as `proof`, including `#defer-proof(<sum>)[Direct proof][...]`. Explicit titles and proof settings at the declaration are preserved. Without a custom title, a standalone proof of a numbered statement links to it. An unnumbered statement uses the ordinary proof heading.

Keep the statement body self-contained. Ordinary labelled display equations can be repeated, and their references still point to the originals. Typst evaluates contextual content again at the new location. Keep state updates and dynamically generated labels outside the repeated body.

See the [complete appendix example](../examples/appendix.typ).

## Template authors

`new-theorem(key, name, ..options)` takes a stable string key, a display name and the statement options above. Here Claim shares the theorem counter and uses a custom style.

```typst
#import "@preview/amsthmst:0.1.0" as thm
#let claim = thm.new-theorem("claim", [Claim], group: "theorem", style: "run-in")
#show: thm.amsthmst.with(
  base-styles: (run-in: thm.definition-style + (format-head: smallcaps, punctuation: [:])),
  styles: (assumption: "run-in"),
  proof: (title: [Argument], qed: [■]),
)
#thm.theorem[Every real square is nonnegative.] <square>
#claim[For real $x$, $1 + x^2 >= 1$ by @square.]
```

Start with `plain-style`, `definition-style` or `remark-style`. The `format-note` function receives the parenthesized note, `format-head` wraps the whole head including punctuation, and `format-body` styles the statement. Adjust `punctuation`, `head-gap` and `indent` as needed.

Statements use non-floating figure anchors with a dedicated kind. Ordinary figures and tables keep their counters. Use `figure.where(kind: image)` when querying only illustrations.

## Examples and checks

Run these commands from the repository root. The test runner requires Python 3.11+ and the Typst CLI.

```sh
typst compile --root . examples/article.typ article.pdf
typst compile --root . examples/custom.typ custom.pdf
typst compile --root . examples/appendix.typ appendix.pdf
python3 tests/run.py
```

Add `--checker /path/to/typst-package-check` for an offline check or `--templates /path/to/ML-conference-template-Typst` to test temporary copies of the [templates](https://github.com/Aphlios/ML-conference-template-Typst).
