// Subject index.
//
// Entries come from two places:
//   1. src/index.toml: regular expressions matched against the text of every
//      chapter. Matching is case-sensitive, so `Sutra` and `sutra` are
//      different patterns. See that file for the syntax.
//   2. `#idx("term")` written in a chapter, for one-off entries no pattern
//      should catch.
// Both leave an invisible marker; `print-index` collects the markers and lists
// each term with the pages it appears on, in Polish alphabetical order.

/// Mark the current spot for the index.
/// - term: the entry as printed in the index.
/// - sort: optional sort key, when the term should not sort as spelled.
/// - see: optional cross-reference ("zob."); the entry then lists no pages.
#let idx(term, sort: none, see: none) = [#metadata((
  term: term,
  sort: sort,
  see: see,
))<index-entry>]

// --- Patterns -------------------------------------------------------------------

// A pattern's own groups become non-capturing, so that capture group n of the
// combined expression identifies pattern n. Write a literal parenthesis as
// `[(]` or `[)]`.
#let _prepare(pattern) = {
  pattern
    .replace(regex("\(([^?])"), m => "(?:" + m.captures.at(0))
    // A space in a pattern also matches a non-breaking space (`~`).
    .replace(" ", "\s")
}

/// Apply the index patterns to `body`. Used by the template on the chapters
/// only, so the table of contents, bibliography and index itself never match.
#let auto-index(patterns, body) = {
  if patterns == none or patterns.len() == 0 { return body }
  let terms = patterns.map(p => (
    entry: p.at("entry", default: p.pattern),
    sort: p.at("sort", default: none),
    see: p.at("see", default: none),
  ))
  let combined = regex(
    patterns.map(p => "(" + _prepare(p.pattern) + ")").join("|"),
  )
  show combined: it => {
    let m = it.text.match(combined)
    let i = if m == none { none } else { m.captures.position(c => c != none) }
    if i == none { return it }
    let t = terms.at(i)
    it + idx(t.entry, sort: t.sort, see: t.see)
  }
  body
}

// --- Polish collation -------------------------------------------------------------

#let _alphabet = "aąbcćdeęfghijklłmnńoópqrsśtuvwxyzźż".clusters()

// Diacritics that are not Polish letters sort as their base letter.
#let _fold = (
  "ā": "a",
  "á": "a",
  "à": "a",
  "ǎ": "a",
  "â": "a",
  "ä": "a",
  "ē": "e",
  "é": "e",
  "è": "e",
  "ě": "e",
  "ê": "e",
  "ī": "i",
  "í": "i",
  "ì": "i",
  "ǐ": "i",
  "î": "i",
  "ō": "o",
  "ò": "o",
  "ǒ": "o",
  "ô": "o",
  "ö": "o",
  "ū": "u",
  "ú": "u",
  "ù": "u",
  "ǔ": "u",
  "ü": "u",
  "ǖ": "u",
  "ǘ": "u",
  "ǚ": "u",
  "ǜ": "u",
  "ñ": "n",
  "ṅ": "n",
  "ṇ": "n",
  "ṃ": "m",
  "ṁ": "m",
  "ṛ": "r",
  "ṝ": "r",
  "ṣ": "s",
  "ṭ": "t",
  "ḍ": "d",
  "ḥ": "h",
  "ḷ": "l",
)

/// The letter a character sorts under, or none for a non-letter.
#let _letter(c) = {
  let c = _fold.at(c, default: c)
  if c in _alphabet { c } else { none }
}

#let _sort-key(s) = {
  let key = ""
  for c in lower(s).clusters() {
    let l = _letter(c)
    if l != none {
      key += str.from-unicode(0x100 + _alphabet.position(x => x == l))
    } else if c == " " {
      key += str.from-unicode(0xff)
    } else if c.to-unicode() > 0x2000 {
      // CJK and other scripts sort after the Latin letters, by code point.
      key += c
    }
    // Punctuation is ignored.
  }
  key + str.from-unicode(0x1) + s
}

// --- Printing -----------------------------------------------------------------------

#let print-index(title: [Indeks]) = {
  heading(numbering: none, title)
  context {
    let entries = (:)
    for m in query(<index-entry>) {
      let v = m.value
      if v.term not in entries {
        entries.insert(v.term, (
          term: v.term,
          sort: v.sort,
          see: v.see,
          pages: (:),
        ))
      }
      if v.see == none {
        let loc = m.location()
        let pg = str(loc.page())
        if pg not in entries.at(v.term).pages {
          let fmt = if loc.page-numbering() == none {
            "1"
          } else {
            loc.page-numbering()
          }
          entries
            .at(v.term)
            .pages
            .insert(
              pg,
              link(loc, numbering(fmt, ..counter(page).at(loc))),
            )
        }
      }
    }

    let sorted = entries
      .values()
      .sorted(key: e => _sort-key(if e.sort == none { e.term } else { e.sort }))

    set par(
      first-line-indent: 0pt,
      justify: false,
      hanging-indent: 1.2em,
      leading: 0.55em,
      spacing: 0.45em,
    )
    set text(size: 10pt)
    columns(2, gutter: 1.5em, {
      let group = none
      for e in sorted {
        let first = lower(if e.sort == none { e.term } else { e.sort })
          .clusters()
          .first()
        let l = _letter(first)
        let g = if l == none { "–" } else { upper(l) }
        if g != group {
          group = g
          block(above: 1.1em, below: 0.5em, sticky: true, text(
            weight: "bold",
            size: 11pt,
            g,
          ))
        }
        let pages = e
          .pages
          .pairs()
          .sorted(key: p => int(p.at(0)))
          .map(p => p.at(1))
        par({
          e.term
          if e.see != none [, _zob._ #e.see]
          if pages.len() > 0 [, #pages.join(", ")]
        })
      }
    })
  }
}
