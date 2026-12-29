#import "../lib.typ": *

#let check(..pairs) = context {
  for (target, expected) in pairs.pos() {
    let it = query(target).first()
    assert.eq(it.func(), figure)
    assert.eq(numbering(it.numbering, ..it.counter.at(it.location())), expected,
              message: "incorrect number for " + repr(target))
  }
}

#set heading(numbering: "1.1.")
#show: amsthmst

First see @thm:a, @lem:a and @cl:a. Later see @app and @group:c.

= Default settings
#theorem[First result][A statement.] <thm:a>
#lemma[Independent stream.] <lem:a>
#definition[A definition.] <def:a>
#remark(numbering: none)[A note][Without a number.]
#remark[The previous remark did not consume a number.] <rem:a>
#let claim = new-theorem("claim", [Claim], group: "theorem", style: "definition")
#claim[Shared with @thm:a.] <cl:a>
#theorem(numbering: none)[Omitted from the counter.]
#theorem(numbering: "I")[Roman numeral.] <thm:b>
#lemma(name: [Fact], note: [Renamed])[The supplement also changes.] <fact>
#context assert.eq(query(<fact>).first().supplement, [Fact])

#amsthmst(shared: true, within: 1, groups: (example: "example"))[
  = Section
  #definition[First.] <group:a>
  == Subsection
  #lemma[Second.] <group:b>
  #heading(numbering: none)[Unnumbered]
  #theorem[Still in section two.] <group:c>
  #example[A separate example.] <ex:a>

  = Another section
  #lemma[First again.] <group:d>
  #theorem[See @group:c, @thm:a and @app.] <group:e>

  #counter(heading).update(0)
  #set heading(numbering: "A.1.")
  = Appendix
  #corollary[The appendix inherits the letter.] <app>
  == Detail
  #proposition(within: 2)[Numbered by subsection.] <sub>
  #assumption(within: 2)[Same subsection.] <sub:b>
]

#example[Back to independent numbering.] <ex:b>
#amsthmst(within: 1, section-numbering: "I", numbering: n => "t" + str(n))[
  = Custom
  #lemma[Custom section and local formats.] <custom>
]
#lemma[Previous scope restored.] <restored>

#amsthmst(within: 1, numbering: n => n)[
  #set heading(numbering: n => n)
  = Integer formatters
  #theorem[Use numeric results from numbering functions.] <integer>
]

#check(
  (<thm:a>, "1"), (<lem:a>, "1"), (<def:a>, "1"), (<rem:a>, "1"),
  (<cl:a>, "2"), (<thm:b>, "III"), (<fact>, "2"),
  (<group:a>, "2.1"), (<group:b>, "2.2"), (<group:c>, "2.3"),
  (<ex:a>, "2.1"), (<group:d>, "3.1"), (<group:e>, "3.2"),
  (<app>, "A.1"), (<sub>, "A.1.1"), (<sub:b>, "A.1.2"),
  (<ex:b>, "2"), (<custom>, "II.t1"), (<restored>, "4"), (<integer>, "3.1"),
)

// Keep a formatter's markup and avoid adding a second separator.
#amsthmst(within: 1)[
  #counter(heading).update(0)
  #set heading(numbering: n => strong[#n.])
  = Bold
  See @bold and @nested.
  #theorem[Already punctuated.] <bold>
  #set heading(numbering: n => [S#text(red, emph[#n.])])
  = Nested markup
  #theorem[The dot is inside two wrappers.] <nested>
  #set heading(numbering: n => strong[#n])
  = No separator
  #theorem[Add exactly one dot.] <bare>
]
#check(
  (<bold>, strong([1] + [.]) + [1]),
  (<nested>, [S#text(red, emph([2] + [.]))] + [1]),
  (<bare>, strong[3] + [.] + [1]),
)
