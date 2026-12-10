#import "layout/template.typ": dissertation

#let cfg = toml("/dissertation.toml")

#show: dissertation.with(
  cfg,
  bibliography: bibliography("bibliography.yml", title: [Bibliografia]),
  index-patterns: toml("index.toml").term,
)

// Chapters, in order. Each one starts with
//   #import "/src/layout/commands.typ": *
#include "chapters/01-wstep.typ"
#include "chapters/02-buddyzm-chan.typ"
#include "chapters/03-biografie-huinenga.typ"
#include "chapters/04-analiza-sutry-platformy.typ"
#include "chapters/05-reperkusje.typ"
#include "chapters/06-zakonczenie.typ"
