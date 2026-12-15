// Terms drawn as trees, one or several side by side. A node is `n(label, ..children)`; `mark: true` frames the
// node in colour, for example where two terms disagree.
#import "@preview/cetz:0.5.3"

#let n(label, mark: false, ..children) = (label: label, mark: mark, children: children.pos())

#let _accent = rgb("#648fff")

#let _tree(node) = (
  (label: node.label, mark: node.mark),
  ..node.children.map(_tree),
)

#let term-tree(node) = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  cetz.tree.tree(
    _tree(node),
    spread: 0.25,
    grow: 0.45,
    draw-node: node => {
      let it = node.content
      content((0, 0), it.label, padding: 0.13,
        frame: if it.mark { "rect" } else { none }, stroke: if it.mark { 1.2pt + _accent } else { none })
    },
    draw-edge: (from, to) => line(from.group-name, to.group-name, stroke: 0.6pt),
  )
})

/// Trees side by side, each with a caption below.
#let term-trees(..trees) = grid(
  columns: trees.pos().len(),
  column-gutter: 1.6cm,
  row-gutter: 0.4cm,
  align: center + top,
  ..trees.pos().map(t => term-tree(t.tree)),
  ..trees.pos().map(t => t.caption),
)
