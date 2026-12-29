#import "../lib.typ": *

// More than five successive copies catch counter and state updates that
// incorrectly read back the output of a previous layout pass.
#set page(width: 480pt, height: 430pt, margin: 20pt, columns: 2)
#set heading(numbering: "1.1.")
#set math.equation(numbering: "(1)")
#show: amsthmst.with(shared: true, within: 1)
#let size = 25

= Results
#for i in range(1, size + 1) {
  let target = label("t" + str(i))
  let eq = label("e" + str(i))
  let end = label("q" + str(i))
  [#theorem[Case #i][The value satisfies $ a = #i. $ #eq] #target]
  defer-proof(target)[Hence $ b = #i. #qedhere $ #end]
}

= Appendix
#for i in range(1, 11) {
  print-proofs(label("t" + str(i)), restate: true)
}
#print-proofs(restate: true)

#context {
  for i in range(1, size + 1) {
    let eq = label("e" + str(i))
    let end = label("q" + str(i))
    assert.eq(query(label("t" + str(i))).len(), 1)
    assert.eq(query(eq).len(), 1)
    assert.eq(query(end).len(), 1)
    assert.eq(counter(math.equation).at(eq), (i,))
    assert.eq(counter(math.equation).at(end), (size + i,))
  }
  assert.eq(counter(math.equation).get(), (2 * size,))
}
