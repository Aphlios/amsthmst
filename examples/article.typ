#import "../lib.typ": *

#set document(title: [Why the mean minimizes squared error])
#set page(width: 171mm, height: 231mm, margin: (x: 21mm, y: 22mm))
#set text(size: 11pt)
#set par(justify: true, leading: .62em)
#set heading(numbering: "1.")
#set math.equation(numbering: "(1)")
#show ref: set text(fill: rgb("#164c74"))
#show: amsthmst.with(shared: true, within: 1)

#align(center, text(size: 18pt, weight: "bold")[Why the mean minimizes squared error])
#v(.5em)
A single number must stand in for a list of observations. How much do we lose
by rounding the mean? The answer follows from a decomposition that also
explains how to pool two samples.

= The best constant

#definition[Squared error][
  For real observations $x_1, ..., x_n$ with $n >= 1$, let
  $L(c) = sum_(i=1)^n (x_i - c)^2$. Write $mu$ for their arithmetic mean.
] <def:loss>

#lemma[Centering][The deviations from $mu$ sum to zero.] <lem:center>

#proof[The sum is $sum_i x_i - n mu = n mu - n mu = 0$.]

#theorem[Cost of replacing the sample mean by an arbitrary constant][
  For the loss in @def:loss, moving the constant from $mu$ to $c$ adds
  exactly $n(c - mu)^2$ to the squared error.
] <thm:shift>

#proof[Write $x_i - c = (x_i - mu) + (mu - c)$ and expand the square.
  The cross term vanishes by @lem:center, leaving
  $ L(c) = L(mu) + n (c - mu)^2. #qedhere $ <eq:loss>
]

#corollary[The unique minimizer is $mu$. Among integers, the minimizers
  are precisely the integers closest to $mu$.]

#example[For $2, 4, 5$, the mean is $11/3$. Choosing $4$ instead adds
  $3 dot (1/3)^2 = 1/3$ to the loss by @eq:loss.]

= Combining two samples

#let claim = new-theorem("claim", [Claim], style: "plain")
#claim[Pooling][
  Two nonempty samples of sizes $m$ and $n$, with means $a$ and $b$, have
  a common optimal constant $c^* = (m a + n b)/(m + n)$ when pooled.
] <claim:pool>

#proof[Proof of @claim:pool][
  The pooled sum is $m a + n b$. Apply @thm:shift to the combined sample
  of $m + n$ observations.
]

#remark(numbering: none)[If the sample sizes differ, giving the two means
  equal weight can change the answer.]
