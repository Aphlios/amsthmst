#import "../lib.typ": amsthmst, theorem, lemma, remark, proof

#let check(lines, gap) = context {
  assert.eq(par.line.numbering, lines)
  assert.eq(par.spacing, gap)
}

// A paper may change its review settings after enabling the package.
#show: amsthmst
#set par.line(numbering: "1")
#set par(spacing: 17pt)
#theorem[First. #check("1", 17pt)] <first>
#proof[By @first. #check("1", 17pt)]

#[
  #set par.line(numbering: none)
  #set par(spacing: .5em)
  #remark(numbering: none)[Unnumbered. #check(none, .5em)]
]
#lemma[Outside the local scope. #check("1", 17pt)]

// Float-specific rules must continue to affect actual figures only.
#show figure: set par.line(numbering: none)
#show figure: set par(spacing: 0pt)
#show: amsthmst
#set par.line(numbering: "I")
#set par(spacing: 8pt)
See @local before its statement.
#theorem[In the manuscript. #check("I", 8pt)] <local>
#figure(rect(width: 8pt), caption: [Real figure. #check(none, 0pt)]) <pic>
#block[
  #set par.line(numbering: none)
  #set par(spacing: 4pt)
  #lemma[Local settings. #check(none, 4pt)]
]
#{
  set par.line(numbering: "a")
  set par(spacing: 6pt)
  context theorem[Dynamically generated. #check("a", 6pt)]
}
#[
  #set par(spacing: 7pt)
  #grid(columns: 1, [#remark[Inside a grid. #check("I", 7pt)]])
]
#lemma[See @pic. #check("I", 8pt)]

#set par.line(numbering: none)
#set par(spacing: 0pt)
#theorem[Appendix. #check(none, 0pt)]
#context {
  assert.eq(query(<local>).first().func(), figure)
  assert.eq(counter(figure.where(kind: image)).at(<pic>), (1,))
}
