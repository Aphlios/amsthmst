#import "../lib.typ": *
#set page(width: 375pt, height: 255pt, margin: 24pt, columns: 2)
#set par(justify: true, spacing: .7em, first-line-indent: (amount: 1em, all: true))
#set par.line(numbering: "1")
#set heading(numbering: "1")
#set math.equation(numbering: "(1)")
// Mimic a template that treats all figures as unnumbered, centered floats.
#show figure: set par.line(numbering: none)
#show figure: set par(spacing: 0pt)
#show figure.caption: it => {
  assert.eq(it.kind, table)
  it
}
#show: amsthmst.with(shared: true, within: 1)

#theorem[Before the first heading.] <early>
= Narrow columns
#definition[An arbitrarily long title that should occupy more than one line
  of this narrow column][
  #context {
    assert.eq(par.line.numbering, "1")
    assert.eq(par.spacing, .7em)
    assert.eq(text.style, "normal")
    assert.eq(align.alignment, start + top)
  }
  We retain all the original paragraph properties. See @early.
] <def>

#theorem[
  #context assert.eq(text.style, "italic")
  #metadata("begin")
  #lorem(55)
  #metadata("middle")
  #lorem(350)
  #metadata("end")
] <long>

#proof[For every integer $a$,
  $ a + 0 = a. #qedhere $ <eq>
]
#figure(table(columns: 2, [A], [B]), caption: [Ordinary caption.]) <tab>
See @long, @eq, @def and @tab.

#context {
  let at(name) = query(metadata.where(value: name)).first().location().position()
  let a = at("begin")
  let b = at("middle")
  let c = at("end")
  assert(c.page > a.page)
  assert(b.x > 187pt or b.page > a.page)
  assert.eq(counter(figure.where(kind: table)).at(<tab>), (1,))
  assert.eq(counter(math.equation).at(<eq>), (1,))
  let el = query(<early>).first()
  assert.eq(numbering(el.numbering, ..el.counter.at(<early>)), "0.1")
}
