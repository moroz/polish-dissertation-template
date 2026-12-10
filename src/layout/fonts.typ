// Font chains shared by the template and the chapter commands.
//
// Gentium (bundled in fonts/) sets Latin text, including Polish, pinyin tone
// marks and IAST. Typst falls back glyph by glyph along the list, so Chinese,
// Japanese and Korean characters go to Noto Serif CJK, fetched into fonts/cjk/
// by `mise run fonts`: traditional forms first, then simplified, Japanese and
// Korean.

#let latin-fonts = ("Gentium", "Libertinus Serif")
#let cjk-fonts = (
  "Noto Serif TC",
  "Noto Serif SC",
  "Noto Serif JP",
  "Noto Serif KR",
)
#let mono-fonts = ("DejaVu Sans Mono",)
