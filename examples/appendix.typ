#import "../lib.typ": *

#set document(title: [Variance from pairwise distances])
#set page(width: 174mm, height: 235mm, margin: (x: 21mm, y: 19mm))
#set text(size: 11pt)
#set par(justify: true, leading: .6em)
#set heading(numbering: "1.")
#set math.equation(numbering: "(1)")
#show ref: set text(fill: rgb("#164c74"))
#show: amsthmst.with(shared: true, within: 1)

#align(center, text(size: 17pt, weight: "bold")[Variance from pairwise distances])
#v(.45em)
Suppose we know the distances between every pair of observations but
have lost the observations themselves. Can we still recover their variance?

= A formula for the variance

Let $x_1, ..., x_n$ be real numbers with mean $mu$, where $n >= 1$.
Write $y_i = x_i - mu$ and let $V = 1/n sum_(i=1)^n y_i^2$.

#lemma[Centering][The deviations $y_i$ sum to zero.] <lem:center>
#defer-proof(<lem:center>)[
  By the definition of the mean,
  $ sum_(i=1)^n y_i = sum_(i=1)^n x_i - n mu = 0. #qedhere $
]

#theorem[Pairwise variance][The pairwise distances determine $V$ through
  $ V = 1/(2 n^2) sum_(i=1)^n sum_(j=1)^n (x_i - x_j)^2. $ <eq:variance>
] <thm:pairs>
#defer-proof(<thm:pairs>)[
  Substitute $x_i - x_j = y_i - y_j$. Expanding the square and applying
  @lem:center to the cross term gives
  $ sum_(i,j) (y_i - y_j)^2
    &= 2n sum_i y_i^2 - 2 (sum_i y_i)^2 \
    &= 2 n^2 V. #qedhere $
]

For two observations a distance $d$ apart, the two off-diagonal terms
in @eq:variance each contribute $d^2$, giving $V = d^2/4$.

#counter(heading).update(0)
#set heading(numbering: "A.1.", supplement: [Appendix])
= Proofs

// Print one proof by itself. Restate the remaining results before their proofs.
#print-proofs(<lem:center>)
#print-proofs(restate: true)

#corollary[Adding the same constant to every observation leaves $V$ unchanged.]
#proof[The distances in @thm:pairs are unchanged.]
