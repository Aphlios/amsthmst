#import "../lib.typ": *

#set page(width: 360pt, height: 320pt, margin: 25pt, columns: 2)
#set heading(numbering: "1.1.")
#set math.equation(numbering: "(1)")
#let remember(head) = { metadata(head); strong(head) }
#let result = new-theorem("result", [Result], group: "theorem", style: "custom")
#let mark = box[#metadata("square")#qed-square]

#amsthmst(
  shared: true, within: 1,
  base-styles: (custom: definition-style + (format-head: remember, punctuation: [:]),),
  proof: (qed: mark,),
)[
  = Main text
  #lemma[First.] <first>
  #defer-proof(<first>, qed: none)[Direct proof][#metadata("last proof") By inspection.]
  #result(numbering: "I")[A long title that wraps onto the next line][
    #context assert.eq(text.style, "normal")
    #metadata("body")
    The following identity holds.
    $ 2 a = a + a. $ <eq:sum>
    See also @first.
  ] <sum>
  #defer-proof(<sum>)[
    #metadata("first proof") By @eq:sum,
    $ a + a = 2 a. #qedhere $ <eq:proof>
  ]
  #remark(numbering: none)[A title][#metadata("remark") Unnumbered.] <note>
  #defer-proof(<note>, title: none)[#metadata("second proof") Omit the heading.]
  See @sum and @eq:proof.
]

// Restatements keep the original style even outside the declaring scope.
#show: amsthmst.with(shared: true, within: 1, proof: (qed: none,))
#counter(heading).update(0)
#set heading(numbering: "A.1")
= Appendix
#restate(<note>)
#print-proofs(<note>, <sum>, restate: true)
#print-proofs()
#print-proofs()
#theorem[The first appendix theorem.] <app>
See @eq:sum, @eq:proof and @app.

#context {
  let number(key) = {
    let it = query(key).first()
    numbering(it.numbering, ..it.counter.at(key))
  }
  assert.eq(number(<sum>), "1.II")
  assert.eq(number(<app>), "A.1")
  assert.eq(query(figure).len(), 4)
  for key in (<first>, <sum>, <note>, <app>, <eq:sum>, <eq:proof>) {
    assert.eq(query(key).len(), 1)
  }
  assert.eq(counter(math.equation).at(<eq:proof>), (2,))
  let records = query(metadata).map(it => it.value)
  let heads = records.filter(v => type(v) == content)
  assert.eq(heads.len(), 2)
  assert.eq(heads.first(), heads.last())
  assert.eq(records.filter(v => type(v) == str and v != "amsthmst.qedhere"), (
    "body", "remark", "remark", "remark", "second proof", "square",
    "body", "first proof", "square", "last proof",
  ))
}
