#import "../lib.typ" as thm

// A journal-like layout assembled using only exported functions and styles.
#let journal = thm.plain-style + (format-note: strong, punctuation: [])
#let claim = thm.new-theorem("claim", [Claim], style: "custom")
#show: thm.amsthmst.with(
  shared: true, groups: (example: "example"),
  base-styles: (
    plain: journal, definition: journal, remark: journal,
    custom: thm.definition-style + (format-head: smallcaps,),
  ),
  styles: (assumption: "custom"),
  proof: (title: [Argument], punctuation: [], qed: box[#metadata("end")]),
)

#thm.definition[First][#context assert.eq(text.style, "italic") Text.] <d>
#thm.example[An independent example.] <e>
#thm.lemma[Next.] <l>
#thm.proof[By @d and @e.]
#claim[#context assert.eq(text.style, "normal") A custom statement.] <c>
#thm.assumption[#context assert.eq(text.style, "normal") A local style.] <a>
#thm.lemma(style: thm.remark-style)[#context assert.eq(text.style, "normal") Override.] <b>
#context {
  let value(key) = {
    let item = query(key).first()
    numbering(item.numbering, ..item.counter.at(key))
  }
  assert.eq((<d>, <e>, <l>, <c>, <a>, <b>).map(value), ("1", "1", "2", "3", "4", "5"))
  assert.eq(query(metadata.where(value: "end")).len(), 1)
}
