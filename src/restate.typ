#import "proof.typ": proof-queue

#let kind = "amsthmst.statement"
#let styled = text(size: 1em, []).func()
#let sequence = [a *b*].func()
#let equations = counter(math.equation)
#let copy-index = counter("amsthmst.repeated-equation")
#let equation-style(target) = state("amsthmst.equation-style." + str(target), (:))

// Keep the renderer on the native figure. Only its first child is typeset,
// so the private metadata never appears in the document's query results.
#let pack(draw) = (context draw(here())) + metadata(draw)
#let original(it) = {
  if it.has("label") {
    context equation-style(it.label).update((pattern: math.equation.numbering,))
  }
  it.body.children.first()
}

#let statement-at(target) = {
  assert(type(target) == label, message: "expected a statement label, got " + repr(target))
  let matches = query(target)
  assert(matches.len() == 1, message: "expected exactly one statement labelled " + repr(target))
  let it = matches.first()
  assert(it.func() == figure and it.kind in (kind, kind + ".unnumbered"),
    message: repr(target) + " is not an amsthmst statement")
  it
}

// Keep labels on the original. Only rebuild containers whose children have
// changed, leaving unrelated content and template styling intact.
#let copy-content(it) = {
  if type(it) != content { return it }
  let f = it.func()
  if f == sequence { return it.children.map(copy-content).join() }
  if f == styled { return styled(copy-content(it.child), it.styles) }
  if f == math.equation {
    if not it.has("label") { return it }
    let fields = it.fields()
    let source = query(fields.remove("label")).first()
    let body = fields.remove("body")
    let fmt = source.numbering
    let value = equations.at(source.location())
    fields.insert("numbering", if fmt != none { n => numbering(fmt, ..value) })
    return math.equation(..fields, body)
  }
  if f in (list, enum, grid, table, stack) and it.has("children") {
    let children = it.children.map(copy-content)
    if not it.has("label") and children == it.children { return it }
    let fields = it.fields()
    let _ = fields.remove("children")
    let _ = fields.remove("label", default: none)
    return f(..fields, ..children)
  }
  if f in (block, box, align, pad, par, strong, emph, smallcaps, underline,
           highlight, list.item, enum.item, grid.cell, table.cell, link) and it.has("body") {
    let copy = copy-content(it.body)
    if not it.has("label") and copy == it.body { return it }
    let fields = it.fields()
    let _ = fields.remove("body")
    let _ = fields.remove("label", default: none)
    if f == align { return align(fields.remove("alignment"), copy) }
    if f == link { return link(fields.remove("dest"), ..fields, copy) }
    return f(..fields, copy)
  }
  if f == text and it.has("label") { return text(it.text) }
  if f == metadata and it.has("label") { return metadata(it.value) }
  it
}

// Replay the original formatting at its original counter position. The copy
// is an ordinary block, so it owns neither a counter step nor a new label.
#let restate(target) = context {
  let it = statement-at(target)
  let draw = it.body.children.last().value
  // Count equations locally, undoing each native step with a relative update.
  // Reading and restoring the current value would take a layout pass per copy.
  copy-index.update(equations.at(it.location()))
  let fmt = equation-style(target).final().at("pattern", default: none)
  set math.equation(numbering: if fmt != none { n => numbering(fmt, copy-index.get().first() + 1) })
  show math.equation.where(block: true): eq => {
    eq
    if eq.numbering != none {
      equations.update(n => n - 1)
      copy-index.step()
    }
  }
  // A declaration inside the original body must only enqueue its proof once.
  proof-queue.update(q => { q.depth += 1; q })
  draw(it.location(), repeat: true)
  proof-queue.update(q => { q.depth -= 1; q })
}
