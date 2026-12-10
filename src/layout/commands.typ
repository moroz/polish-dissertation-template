// Commands for use in chapters. Each chapter starts with
//
//   #import "/src/layout/commands.typ": *
//
// Keep the look of every command here, never in src/chapters/, so the whole
// dissertation changes in one place.

#import "fonts.typ": cjk-fonts, latin-fonts
#import "index.typ": idx

// --- Romanised names and terms ----------------------------------------------

/// Pinyin transcription of a Chinese term: italic, never hyphenated.
/// `#pinyin[Liùzǔ Tánjīng]`
#let pinyin(body) = text(hyphenate: false, style: "italic", body)

/// Romanised personal name (`#nazwisko[Dàjiàn Huìnéng]`): upright, never hyphenated.
#let nazwisko(body) = text(hyphenate: false, body)

/// Romanised place name (`#toponim[Guǎngdōng]`): upright, never hyphenated.
#let toponim(body) = text(hyphenate: false, body)

/// Keep a word or phrase from being hyphenated.
#let nohyphen(body) = text(hyphenate: false, body)

// --- Scripts other than Chinese -------------------------------------------------
// Chinese needs no command: the main font chain covers it. Japanese and Korean
// are wrapped so they get their own glyph forms and line-breaking rules.

/// Japanese text: `#ja[道元禅師]`.
#let ja(body) = text(
  lang: "ja",
  font: latin-fonts + ("Noto Serif JP",) + cjk-fonts,
  body,
)

/// Korean text: `#ko[선]`.
#let ko(body) = text(
  lang: "ko",
  font: latin-fonts + ("Noto Serif KR",) + cjk-fonts,
  body,
)

// --- Quotations ---------------------------------------------------------------

/// Long quotation set off as an italic block.
#let longquote(body) = {
  set par(leading: 0.65em, first-line-indent: 0pt)
  quote(block: true, text(style: "italic", body))
}

/// Shorthand used after a citation that repeats the previous one.
#let ibid = [ (_Ibidem_).]

/// A poem in its original script beside its translation, e.g. a Chinese verse
/// and its Polish rendering. Each argument is the lines of one column, with `\`
/// ending every line but the last.
///
///   #verse-pair(
///     [身是菩提樹 \ 心如明鏡臺],
///     [Ciało jest drzewem Bodhi, \ Umysł --- jasną lustrzaną podstawą.],
///   )
#let verse-pair(original, translation, columns: (40%, 60%)) = {
  set par(first-line-indent: 0pt, justify: false, leading: 0.45em)
  // Chinese glyphs have taller line boxes than Latin ones, so the columns
  // would drift apart line by line. A fixed box per line for both scripts
  // keeps every original line level with its translation.
  set text(top-edge: 0.9em, bottom-edge: -0.3em)
  block(
    above: 1.2em,
    below: 1.2em,
    grid(
      columns: columns,
      inset: (left: 1.5em),
      original, text(style: "italic", translation),
    ),
  )
}

// --- Cross-references ---------------------------------------------------------

/// An invisible point to refer to: put `#anchor<name>` where the reference
/// should land, then write `#pageref(<name>)` to print its page number.
/// Headings, figures and footnotes can carry a label directly instead.
#let anchor = metadata("anchor")

/// The page number of a label, as a link to it: `na str. #pageref(<DingHui>)`.
#let pageref(target) = context {
  let loc = locate(target)
  let numbering = if loc.page-numbering() == none {
    "1"
  } else {
    loc.page-numbering()
  }
  link(loc, std.numbering(numbering, ..counter(page).at(loc)))
}
