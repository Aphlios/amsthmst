#import "styles.typ": render, style-names
#import "proof.typ": proof-options
#import "restate.typ": kind, styled, original, pack, copy-content

// Keep the figure itself as the return value. A context, styled wrapper or
// sequence around it would capture the user's trailing <label>.
#let counted = figure.where(kind: kind)
#let uncounted = figure.where(kind: kind + ".unnumbered")
#let options = state("amsthmst.options", none)
#let default-styles = (
  definition: "definition", assumption: "definition", example: "definition", remark: "remark",
)

// A set rule wraps its scope in styled content. Only reopen scopes containing
// statements. Nested style scopes get their own turn when Typst renders them.
#let contextual = (context none).func()
#let has-statement(elem) = {
  if type(elem) != content { return false }
  if elem.func() == figure {
    return elem.at("kind", default: auto) in (kind, kind + ".unnumbered")
  }
  if elem.has("children") { return elem.children.any(has-statement) }
  elem.has("body") and has-statement(elem.body)
}

#let amsthmst(
  shared: false, within: none, numbering: "1", section-numbering: auto,
  groups: (:), base-styles: (:), styles: (:), above: 1em, below: 1em,
  proof: (:), body,
) = context {
  assert(numbering != none, message: "use numbering: none on an individual statement or new-theorem")
  let previous = options.get()
  let previous-proof = proof-options.get()
  options.update((
    shared: shared, within: within, numbering: numbering,
    section-numbering: section-numbering, groups: groups, styles: default-styles + styles,
    base-styles: style-names + base-styles, above: above, below: below,
  ))
  proof-options.update(previous-proof + proof)

  // Capture the surrounding paragraph before a template's figure show-set
  // rules take effect. A context can itself generate a statement dynamically.
  show contextual: scope => {
    let lines = par.line.numbering
    let spacing = par.spacing
    show selector(counted).or(uncounted): it => {
      set align(start)
      set par.line(numbering: lines)
      set par(spacing: spacing)
      original(it)
    }
    scope
  }
  show styled: it => {
    if has-statement(it.child) { styled(context it.child, it.styles) }
    else { it }
  }
  context body
  proof-options.update(previous-proof)
  options.update(previous)
}

// The native figure counter identifies the target, including when a reference
// precedes it. The named stream advances once inside each numbered statement,
// just after the anchor. Its value at the anchor counts preceding statements.
#let stream(opts, key, group) = {
  let fallback = if opts.shared { "theorem" } else { key }
  let id = if group == auto { opts.groups.at(key, default: fallback) } else { group }
  counter("amsthmst.group." + id)
}

// Inspect the last text run without flattening a formatter's styled output.
#let ends-in-dot(part) = {
  if type(part) != content { return false }
  if part.func() == text { return part.text.ends-with(".") }
  if part.has("children") and part.children.len() > 0 {
    return ends-in-dot(part.children.last())
  }
  if part.has("child") { return ends-in-dot(part.child) }
  if part.has("body") { return ends-in-dot(part.body) }
  false
}

#let section-prefix(part) = {
  if type(part) == int { part = str(part) }
  if type(part) == str { return part.trim(".", at: end) + "." }
  if type(part) != content { return [#part.] }
  if ends-in-dot(part) { part } else { part + [.] }
}

#let display-at(loc, opts, stream, within, pattern) = {
  let index = stream.at(loc).first() + 1
  let depth = if within == auto { opts.within } else { within }
  let prefix = ""
  if depth != none {
    assert(type(depth) == int and depth > 0, message: "within must be none or a positive heading level")
    let heads = query(selector(heading).before(loc))
    let section = heads.rev().find(h => h.level <= depth and h.numbering != none)
    if section == none {
      prefix = "0."
    } else {
      let start = section.location()
      index -= stream.at(start).first()
      let fmt = opts.section-numbering
      if fmt == auto { fmt = section.numbering }
      prefix = section-prefix(numbering(fmt, ..counter(heading).at(start)))
    }
  }
  let fmt = if pattern == auto { opts.numbering } else { pattern }
  let value = numbering(fmt, index)
  if type(value) == int { value = str(value) }
  prefix + value
}

#let statement(
  key, name: auto, style: auto, group: auto, within: auto, numbering: auto,
  note: none, above: auto, below: auto, breakable: true, ..args
) = {
  let parts = args.pos()
  assert(parts.len() in (1, 2), message: key + " expects [body] or [note][body]")
  assert(args.named().len() == 0, message: "unknown statement options: " + repr(args.named().keys()))
  assert(parts.len() == 1 or note == none, message: key + " received two notes")
  let title = if parts.len() == 2 { parts.first() } else { note }
  let numbered = numbering != none
  let format(n) = {
    let target = query(counted).at(n - 1, default: none)
    if target == none { return "?" }
    let loc = target.location()
    let opts = options.at(loc)
    if opts == none { return "?" } // The statement reports the missing show rule.
    display-at(loc, opts, stream(opts, key, group), within, numbering)
  }
  let draw(loc, repeat: false) = {
    let opts = options.at(loc)
    assert(opts != none, message: "add #show: amsthmst before your statements")
    let chosen = if style == auto { opts.styles.at(key, default: "plain") } else { style }
    if type(chosen) == str { chosen = opts.base-styles.at(chosen) }
    let count = stream(opts, key, group)
    let number = if numbered { display-at(loc, opts, count, within, numbering) }
    if numbered and not repeat { count.step() }
    render(
      chosen, name, number,
      if repeat { copy-content(title) } else { title },
      if repeat { copy-content(parts.last()) } else { parts.last() },
      if above == auto { opts.above } else { above },
      if below == auto { opts.below } else { below },
      breakable,
    )
  }
  figure(
    kind: if numbered { kind } else { kind + ".unnumbered" },
    placement: none, outlined: false, supplement: name,
    numbering: if numbered { format },
    pack(draw),
  )
}

#let new-theorem(key, name, ..options) = statement.with(key, name: name, ..options)
#let theorem = new-theorem("theorem", [Theorem])
#let lemma = new-theorem("lemma", [Lemma])
#let proposition = new-theorem("proposition", [Proposition])
#let corollary = new-theorem("corollary", [Corollary])
#let definition = new-theorem("definition", [Definition])
#let assumption = new-theorem("assumption", [Assumption])
#let example = new-theorem("example", [Example])
#let remark = new-theorem("remark", [Remark])
