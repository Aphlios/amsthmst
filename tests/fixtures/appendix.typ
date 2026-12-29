#appendix[
  = Proofs
  #restate(<lem:double>)
  #print-proofs(<thm:even>, restate: true)
  #print-proofs()
  #print-proofs()
  #theorem[Subtraction][By @thm:even and @lem:neg, the difference is even.] <thm:diff>
  See @eq:closure, @eq:half and @thm:diff.

  #context {
    for key in (<lem:double>, <thm:even>, <lem:neg>, <eq:closure>, <eq:half>, <thm:diff>) {
      assert.eq(query(key).len(), 1)
    }
    let markers = ("doubling", "closure", "negation", "sum proof", "negation proof")
    let values = query(metadata).map(it => it.value).filter(value => value in markers)
    assert.eq(values, ("doubling", "closure", "negation", "doubling", "closure",
                       "sum proof", "negation proof"))
    let equations = counter(math.equation)
    assert.eq(equations.at(<eq:half>).first(), equations.at(<eq:closure>).first() + 1)
    let number(key) = {
      let it = query(key).first()
      numbering(it.numbering, ..it.counter.at(key))
    }
    // The templates use independent, document-wide shared, or section counters.
    let main = number(<thm:even>)
    let next = number(<thm:diff>)
    if main.contains(".") {
      assert.eq(next, "A.1")
    } else {
      let step = int(number(<lem:neg>)) - int(number(<lem:double>))
      assert(step in (1, 2))
      assert.eq(next, str(int(main) + step))
    }
  }
]
