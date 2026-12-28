#import "../lib.typ" as thm

#set page(width: 148mm, height: auto, margin: 18mm)
#set heading(numbering: "1.1")
#let observation = thm.new-theorem(
  "observation", [Observation], group: "theorem",
  style: thm.definition-style + (
    format-head: smallcaps, punctuation: [:], head-gap: .35em,
  ),
)
#show: thm.amsthmst.with(within: 1, proof: (title: [Argument], qed: [■]))

= Convexity

#thm.definition[A function $f: RR -> RR$ is convex if
  $f(t x + (1-t)y) <= t f(x) + (1-t)f(y)$ for all $x,y in RR$ and $0 <= t <= 1$.]

#thm.theorem[Midpoints][If $f$ is convex, then
  $f((x+y)/2) <= (f(x)+f(y))/2$.] <thm:mid>

#thm.proof[Set $t = 1/2$ in the definition of convexity.]

#observation[Equality in @thm:mid need not imply $x=y$. See @obs:affine.]

#counter(heading).update(0)
#set heading(numbering: "A.1", supplement: [Appendix])
= Equality

#observation[Affine functions][For $f(x) = a x + b$, both sides of the
  midpoint inequality equal $a (x+y)/2 + b$ for every $x$ and $y$.] <obs:affine>
