#import "titlepage.typ": titlepage
#import "fonts.typ": cjk-fonts, latin-fonts, mono-fonts
#import "index.typ": auto-index, print-index

/// The dissertation layout.
/// - cfg: the contents of dissertation.toml.
/// - bibliography: a `bibliography(...)` call, printed after the chapters.
/// - index-patterns: the `term` array of src/index.toml; `none` for no index.
#let dissertation(cfg, bibliography: none, index-patterns: none, body) = {
  let title-lines = cfg.title.split("\n")

  set document(
    title: title-lines.join(" "),
    author: cfg.author.name,
  )

  set text(
    font: latin-fonts + cjk-fonts,
    size: 12pt,
    lang: cfg.at("lang", default: "pl"),
    region: cfg.at("region", default: "PL"),
  )

  // Polish typesetting: a one-letter word (a, i, o, u, w, z) never ends a line.
  show regex("\b[aiouwzAIOUWZ] "): it => it.text.trim() + sym.space.nobreak

  // Title page (unnumbered)
  titlepage(cfg)

  // Running heads: the chapter on even (left) pages, the section on odd
  // (right) pages, none on a page that opens a chapter.
  let running-head = context {
    let here-page = here().page()
    let opens-chapter = query(heading.where(level: 1)).any(h => (
      h.location().page() == here-page
    ))
    if opens-chapter { return }

    let last(sel) = {
      let on-page = query(sel).filter(h => h.location().page() == here-page)
      if on-page.len() > 0 { return on-page.first() }
      let before = query(sel.before(here()))
      if before.len() > 0 { before.last() } else { none }
    }
    let chapter = last(heading.where(level: 1))
    if chapter == none { return }
    let section = last(heading.where(level: 2))
    if (
      section != none and section.location().page() < chapter.location().page()
    ) {
      section = none
    }

    let show-heading(hd) = {
      if hd.numbering != none {
        numbering(hd.numbering, ..counter(heading).at(hd.location()))
        h(0.6em)
      }
      hd.body
    }

    set text(size: 10pt)
    if calc.even(here-page) {
      align(left, show-heading(chapter))
    } else {
      align(right, show-heading(if section != none {
        section
      } else {
        chapter
      }))
    }
    v(-0.6em)
    line(length: 100%, stroke: 0.3pt)
  }

  // Main document page geometry and centered bottom page numbering
  set page(
    paper: "a4",
    margin: (inside: 3.5cm, outside: 2.5cm, top: 2.5cm, bottom: 2.5cm),
    numbering: "1",
    number-align: center,
    header: running-head,
  )

  set par(
    justify: true,
    leading: 0.8em,
    spacing: 0.8em,
    // Polish typography indents the first paragraph after a heading too.
    first-line-indent: (amount: 1.5em, all: true),
  )

  set footnote.entry(indent: 0em)
  show footnote.entry: set par(leading: 0.6em, first-line-indent: 0pt)

  // Chapter and section headings
  set heading(numbering: "1.1")

  show heading.where(level: 1): it => {
    pagebreak(weak: true)
    set par(first-line-indent: 0pt, justify: false, leading: 0.55em)
    v(1.2em)
    text(size: 19pt, weight: "bold")[#it]
    v(0.8em)
  }

  // Sections: clear space above, less below, so a title binds to its text.
  // (Spacing goes on the heading's block: `v()` inside a show rule collapses
  // into the paragraph spacing and leaves the title cramped.)
  show heading.where(level: 2): set block(above: 2.2em, below: 1.1em)
  show heading.where(level: 2): set text(size: 14pt)
  show heading.where(level: 3): set block(above: 1.8em, below: 0.9em)
  show heading.where(level: 3): set text(size: 12pt)
  show heading.where(level: 2).or(heading.where(level: 3)): set par(
    first-line-indent: 0pt,
    justify: false,
  )

  // Inline and block code styling
  show raw.where(block: false): it => box(
    fill: luma(242),
    inset: (x: 3pt, y: 0pt),
    outset: (y: 2.5pt),
    radius: 2pt,
    text(font: mono-fonts, size: 9.5pt, it),
  )

  show raw.where(block: true): it => {
    set par(first-line-indent: 0pt, justify: false, leading: 0.6em)
    block(
      width: 100%,
      fill: luma(246),
      stroke: 0.5pt + luma(215),
      inset: 10pt,
      radius: 3pt,
      text(font: mono-fonts, size: 9pt, it),
    )
  }

  // Figures and tables
  show figure.caption: it => text(size: 10pt, fill: luma(70), it)

  // Bibliography: APA, in the document language
  // APA 7 from the CSL repository, with "et al." in the Polish locale
  set std.bibliography(style: "apa.csl", full: true)
  show std.bibliography: set par(
    first-line-indent: 0pt,
    hanging-indent: 1.5em,
    spacing: 0.9em,
  )

  // Table of Contents ("Spis treści" in Polish)
  {
    set par(first-line-indent: 0pt, justify: false, leading: 0.65em)
    outline(
      indent: auto,
      depth: 3,
    )
  }

  // Body chapters, with the index patterns applied to them alone
  auto-index(index-patterns, body)

  if bibliography != none { bibliography }

  if index-patterns != none { print-index() }
}
