#import "lib.typ": theorem, lemma, proof, qedhere, thm
#import thm: restate, defer-proof, print-proofs

= Parity
#set math.equation(numbering: "(1)")
#lemma[Doubling][#metadata("doubling") Twice any integer is even.] <lem:double>
#proof[Write the integer as $a$. Then $ 2 a = a + a. #qedhere $]

#theorem[Closure under addition of any two even integers][
  #metadata("closure")
  If $m=2a$ and $n=2b$, their sum is even.
  $ m+n=2(a+b). $ <eq:closure>
] <thm:even>
#defer-proof(<thm:even>)[
  #metadata("sum proof")
  By @lem:double and @eq:closure,
  $ (m+n)/2 = a+b. #qedhere $ <eq:half>
]

#lemma[Negation][#metadata("negation") The negative of an even integer is even.] <lem:neg>
#defer-proof(<lem:neg>)[#metadata("negation proof") Write $-m=2(-a)$.]
See @thm:even, @lem:neg and @eq:half.
