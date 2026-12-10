// Title page in the usual Polish layout: institution at the top, author and
// album number, the title in Polish and in English, the supervisor, and the
// city and year at the bottom. Everything comes from dissertation.toml.

#let titlepage(cfg) = {
  let inst = cfg.at("institution", default: (:))
  let author = cfg.at("author", default: (:))
  let supervision = cfg.at("supervision", default: (:))
  let year = str(cfg.at("date", default: "")).slice(0, 4)
  // A "\n" in a title in dissertation.toml is a line break on this page.
  let lines(s) = str(s).replace("'", "’").split("\n").join(linebreak())

  let inst-lines = (
    inst.at("name", default: none),
    inst.at("faculty", default: none),
    inst.at("department", default: none),
    inst.at("program", default: none),
  ).filter(x => x != none and x != "")

  page(
    paper: "a4",
    margin: (left: 3.5cm, right: 2.5cm, top: 2.5cm, bottom: 2.5cm),
    numbering: none,
    header: none,
    footer: none,
  )[
    #set par(first-line-indent: 0pt, justify: false)

    // Top centered institution block
    #align(center)[
      #set par(leading: 0.55em)
      #text(size: 13.5pt, weight: "bold")[
        #inst-lines.join(linebreak())
      ]
    ]

    #v(1fr)

    // Left-aligned author & album number block
    #align(left)[
      #set par(leading: 0.45em)
      #text(size: 15.5pt, weight: "bold")[#author.name]
      #if author.at("student_id", default: none) != none [
        \ #text(size: 11pt)[nr albumu: #author.student_id]
      ]
    ]

    #v(10mm)

    // Centered title block: Polish, then English
    #align(center)[
      #set par(leading: 0.55em)
      #text(size: 21pt, weight: "bold")[#lines(cfg.title)]
      #if cfg.at("title_en", default: none) != none [
        #v(0.8em)
        #text(size: 14pt, weight: "bold", lang: "en")[#lines(cfg.title_en)]
      ]
    ]

    #v(1.5fr)

    // Right-pushed, left-aligned supervision block
    #align(right)[
      #box(width: auto)[
        #align(left)[
          #set par(leading: 0.65em)
          #text(size: 12.5pt)[
            #cfg.at("type", default: "Praca dyplomowa") napisana \
            pod kierunkiem \
            *#supervision.supervisor*
          ]
        ]
      ]
    ]

    #v(16mm)

    // Bottom centered city & year
    #align(center)[
      #text(size: 12.5pt)[
        #if inst.at("city", default: none) != none [#inst.city ]#year
      ]
    ]
  ]
}
