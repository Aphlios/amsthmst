# amsthmst
amsthm in Typst

[中文说明](README.zh-CN.md)

Typeset theorems, definitions and proofs in the style of LaTeX's `amsthm`.
There are no runtime dependencies. Statements can span columns and pages,
and long titles wrap with the first paragraph. Use native labels and `@`
references, including forward references.

## Start locally

This is the development version, 0.1.0, for Typst 0.15.0 or later.
Choose either way to use the package before publication.

- For a project copy, put `lib.typ`, `src/` and `LICENSE` in an `amsthmst/`
  folder and use `#import "amsthmst/lib.typ": *` in your manuscript.
- For the local package imports below, copy the checkout to
  `packages/local/amsthmst/0.1.0/` and run
  `typst compile --package-path packages main.typ`.

Add the show rule after your document template.

```typst
#import "@local/amsthmst:0.1.0": *
#set heading(numbering: "1.1")
#show: amsthmst.with(shared: true, within: 1)

= Integers
#definition[Even][An integer is even if it is a multiple of two.] <def:even>
#theorem[Addition][The sum of two even integers is even.] <thm:sum>
#proof[By @def:even the integers have the form $2 a$ and $2 b$. Hence
  $ 2 a + 2 b = 2 (a + b). #qedhere $
]
Applying @thm:sum twice covers three summands.
```

To try the examples in this repository, run these commands from its root.

```sh
typst compile --root . examples/article.typ article.pdf
typst compile --root . examples/custom.typ custom.pdf
```

## Statements and numbering

Use `#show: amsthmst` for independent document-wide counters. Each environment
accepts `[body]`, `[note][body]` or `(note: [title])[body]`.

| Default style | Environments | Head and body |
| --- | --- | --- |
| `"plain"` | `theorem`, `lemma`, `proposition`, `corollary` | Bold head, italic body |
| `"definition"` | `definition`, `assumption`, `example` | Bold head, upright body |
| `"remark"` | `remark` | Italic head, upright body |

Configure the whole document with `#show: amsthmst.with(...)`.

| Option | Effect |
| --- | --- |
| `shared: true` | Use the same counter group, `"theorem"`, for all statements. |
| `groups: (lemma: "theorem")` | Share only selected counters. Explicit groups take precedence over `shared`. |
| `within: 1` or `within: 2` | Restart at each numbered section or subsection, respectively. The default is `none`. |
| `numbering: "I"` | Format the local index with a pattern or a function. Default `"1"`. |
| `section-numbering: "A.1"` | Override the prefix. By default it follows the target heading, including appendix letters. |
| `above`, `below` | Set the vertical block spacing. Both default to `1em`. |
| `base-styles`, `styles` | Define named styles and assign them to environment keys. |
| `proof` | Set proof defaults with a dictionary of proof options. |

Turn on heading numbering when using `within`. Unnumbered headings do not
reset the sequence. Before the first numbered heading, the prefix is `0.`.
Group counters continue across scopes. For an appendix, reset
`#counter(heading).update(0)` and use `#set heading(numbering: "A.1")`.

On a statement, override `name` (also used in references), `group`, `within`,
`numbering`, `style`, `above`, `below` or `breakable`. Use
`#remark(numbering: none)[...]` for an unnumbered statement. It consumes no
number and cannot be referenced by number. A short statement or proof can
stay together with `breakable: false`.

## Template authors

The package has no venue-specific settings. For example, to share one sequence
except for examples, set
`#show: amsthmst.with(shared: true, groups: (example: "example"))`.
With the default independent numbering, a custom statement can join just
the theorem sequence.

```typst
#import "@local/amsthmst:0.1.0" as thm
#let claim = thm.new-theorem("claim", [Claim], group: "theorem", style: "run-in")
#show: thm.amsthmst.with(
  base-styles: (run-in: thm.definition-style + (format-head: smallcaps, punctuation: [:])),
  styles: (assumption: "run-in"),
  proof: (title: [Argument], qed: [■]),
)
#thm.theorem[Every square is nonnegative.] <square>
#claim[For real $x$, $1 + x^2 >= 1$ by @square.]
```

`new-theorem(key, name, ..options)` accepts the statement options above.
Use a stable string key and a display name in the language of your paper.
The exported style dictionaries are `plain-style`, `definition-style` and
`remark-style`. Each accepts `format-head`, `format-note` and `format-body`
functions and the values `punctuation`, `head-gap` and `indent`.
The note formatter receives the parenthesized note. The head formatter wraps
the whole head, including its note and punctuation.

The native anchor is a non-floating, unoutlined figure with a dedicated kind.
Filter lists of figures by kind, for example `figure.where(kind: image)`.
A statement's displayed number is given by its numbering function applied to
its native counter at the label. Ordinary figures and tables keep their counters.

## Proofs

Use `#proof[body]` or `#proof[Proof of @square][body]`. Customize `title`,
`format-head`, `punctuation`, `head-gap`, `indent`, `above`, `below`,
`breakable` and `qed`. The default end mark is `qed-square`. Pass `qed: none`
to suppress it or `title: none` to omit the head.

Place `#qedhere` directly in the final display equation, just before its
closing dollar sign. This preserves the equation's own label and number.
The marked display stays on one page. When space runs out, the square moves
to the right of the next line.

## Checks

With Python 3.11+ and the Typst CLI, `python3 tests/run.py` stages the public
package in a temporary `@local` registry and compiles the tests and examples.
Add `--checker /path/to/typst-package-check` for an offline package check.
Use `--templates /path/to/ML-conference-template-Typst` to run against the
[standalone templates](https://github.com/Aphlios/ML-conference-template-Typst)
that use amsthmst. Only temporary copies are modified.

[MIT License](LICENSE)
