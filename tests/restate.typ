#import "../lib.typ": *

#set page(width: 390pt, height: 290pt, margin: 24pt, columns: 2)
#set par.line(numbering: "1")
#show figure: set par.line(numbering: none)
#show: amsthmst

// Observe the actual output of the equation formatters, including a display
// with no label. Copies must leave later equations and references intact.
#set math.equation(numbering: n => { metadata(("source", n)); [(#n)] })
#theorem[Identities][
  #list([Sum $ 2+1=3. $ <sum>])
  #grid(columns: 1, [#block[Difference $ 3-1=2. $ <diff>]])
  Product $ 2 times 3=6. $
  #defer-proof(<ids>)[#metadata("once") By calculation.]
] <ids>

#set math.equation(numbering: n => { metadata(("appendix", n)); [A#n] })
#restate(<ids>)
#print-proofs()
The next equation is $ 4=4. $ <next>

#context {
  for key in (<ids>, <sum>, <diff>, <next>) { assert.eq(query(key).len(), 1) }
  let values = query(metadata).map(it => it.value)
  let original = (("source", 1), ("source", 2), ("source", 3))
  assert.eq(values.slice(0, 8), original + original + ("once", ("appendix", 4)))
}

// Both occurrences must flow through narrow columns and retain review lines.
#lemma[
  #context assert.eq(par.line.numbering, "1")
  #metadata("begin") #lorem(270) #metadata("end")
] <long>
#defer-proof(<long>)[
  #context assert.eq(par.line.numbering, "1")
  #metadata("proof begin") #lorem(260) #metadata("proof end")
]
#print-proofs(restate: true)
#context {
  let pages(tag) = query(metadata.where(value: tag)).map(it => it.location().page())
  assert.eq(pages("begin").len(), 2)
  for (start, finish) in pages("begin").zip(pages("end")) { assert(start < finish) }
  assert.eq(pages("proof begin").len(), 1)
  assert(pages("proof begin").first() < pages("proof end").first())
}
