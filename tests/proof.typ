#import "../lib.typ": amsthmst, proof, qed-square, qedhere

#set page(width: 300pt, height: 400pt, margin: 25pt)
#set par.line(numbering: "1")

// Record where each custom symbol actually lands, including accidental copies.
#let mark(name) = box[#metadata(name)#qed-square]
#proof(qed: mark("inline"))[Write $a = 2 x$ and $b = 2 y$.]
#proof(qed: mark("display"))[
  Taking the sum gives
  $ a + b = 2 (x + y). #qedhere $ <eq:sum>
]
#proof(qed: mark("wide"))[
  After cancellation, the terms that remain are
  $ a + b + c + d + e + f + g + h + i + j + k + l + m. #qedhere $ <eq:wide>
]

#set math.equation(numbering: "(1)")
#proof(qed: mark("numbered"), breakable: false)[Proof by substitution][
  By the same argument,
  $ a - b = 2 (x - y). #qedhere $ <eq:difference>
]
#proof(qed: mark("outer"))[
  We also need the following identity.
  #proof(qed: mark("inner"))[Calculation][
    $ a b &= (2 x)(2 y) \
          &= 4 x y. #qedhere $ <eq:product>
  ]
  Apply @eq:difference to @eq:product.
]

#amsthmst(proof: (title: [Argument], qed: mark("preset"), format-head: strong))[
  #proof[The first term vanishes.]
  #proof(qed: none, title: none)[This proof omits both the heading and the mark.]
  #proof(qed: mark("custom"), title: [Conclusion], punctuation: [:])[Done.]
]

#context {
  let position(name) = {
    let hits = query(metadata.where(value: name))
    assert.eq(hits.len(), 1, message: "expected a single proof mark for " + name)
    hits.first().location().position()
  }
  for name in ("display", "wide", "numbered", "inner", "outer", "preset", "custom") {
    assert(calc.abs(position(name).x - position("inline").x) < .01pt)
  }
  assert(position("wide").y > locate(<eq:wide>).position().y + 10pt)
  for (name, key) in (("display", <eq:sum>), ("numbered", <eq:difference>)) {
    let pos = locate(key).position()
    assert.eq(position(name).page, pos.page)
    assert(calc.abs(position(name).y - pos.y) < 5pt)
  }
  assert.eq(counter(math.equation).at(<eq:difference>), (1,))
  assert.eq(counter(math.equation).at(<eq:product>), (2,))
}

#set page(columns: 2, height: 240pt, width: 400pt)
#proof[
  #metadata("start")
  #lorem(180)

  This concludes the proof.
  #metadata("finish")
]
#context {
  let page-of(name) = query(metadata.where(value: name)).first().location().page()
  assert(page-of("finish") > page-of("start"))
}
