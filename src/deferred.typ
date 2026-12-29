#import "restate.typ": statement-at, restate as repeat-statement
#import "proof.typ": defaults, proof-args, proof-options, proof-queue, proof

// Keep the proof as unevaluated content. Its equations, counters and anchors
// are created only where the proof is printed.
#let defer-proof(target, ..args) = {
  let (named, body) = proof-args(args)
  // Record the source location on the first pass. Resolving the reference
  // before queuing would delay every proof and its QED mark by a layout pass.
  context {
    let entry = (target: target, loc: here(), named: named, body: body)
    proof-queue.update(q => {
      if q.depth == 0 { q.entries.push(entry) }
      q
    })
  }
  context { let _ = statement-at(target) }
}

#let print-proofs(restate: false, ..args) = context {
  assert(args.named().len() == 0, message: "unknown print-proofs options: " + repr(args.named().keys()))
  assert(type(restate) == bool, message: "restate must be true or false")
  let targets = args.pos().dedup()
  let queue = proof-queue.get().entries
  let selected = if targets.len() == 0 {
    queue
  } else {
    targets.map(target => {
      let matches = queue.filter(entry => entry.target == target)
      assert(matches.len() > 0, message: "no pending proof for " + repr(target))
      matches
    }).flatten()
  }
  // Consume only the requested entries. A later call can print the rest.
  proof-queue.update(q => {
    q.entries = q.entries.filter(entry => targets.len() > 0 and entry.target not in targets)
    q
  })
  let previous = none
  for entry in selected {
    if restate and previous != entry.target { repeat-statement(entry.target) }
    previous = entry.target
    let explicit = proof-options.at(entry.loc) + entry.named
    let opts = defaults + explicit
    if not restate and "title" not in explicit and statement-at(entry.target).numbering != none {
      opts.title = [Proof of #ref(entry.target)]
    }
    proof(..opts, entry.body)
  }
}
