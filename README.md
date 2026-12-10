# Szablon pracy dyplomowej w Typst

Szablon polskiej pracy licencjackiej lub magisterskiej w [Typst](https://typst.app/).
Jako przykładowa treść służy praca licencjacka *Narodziny legendy. Sutra
Platformy Szóstego Patriarchy Chan* (UAM, 2016). Zastąp ją własną.

## Pierwsze uruchomienie

Potrzebny jest tylko [mise](https://mise.jdx.dev/), który sam zainstaluje
Typst, uv i PowerShell:

```sh
mise install
mise run build      # out/dissertation.pdf
```

Przy pierwszym budowaniu `mise run fonts` pobiera fonty Noto Serif CJK
(ok. 66 MB) do `src/layout/fonts/cjk/`. Nie trafiają one do repozytorium.

Inne zadania: `mise run watch` (kompilacja przy każdym zapisie),
`mise run pages` (strony jako PNG w `out/pages/`), `mise run index-report`
(jak wzorce indeksu pasują do tekstu), `mise run fmt` (formatowanie wszystkich
plików, także rozdziałów, do 80 kolumn; wydruk się nie zmienia), `mise run clean`.

## Gdzie co jest

| Plik                       | Zawartość                                                       |
| :------------------------- | :-------------------------------------------------------------- |
| `dissertation.toml`        | tytuł (po polsku i angielsku), autor, uczelnia, promotor, rok    |
| `src/main.typ`             | kolejność rozdziałów                                            |
| `src/chapters/*.typ`       | rozdziały                                                       |
| `src/bibliography.yml`     | bibliografia (format Hayagriva, wydruk w stylu APA)             |
| `src/index.toml`           | wzorce (wyrażenia regularne) budujące indeks                    |
| `src/layout/commands.typ`  | polecenia do użycia w rozdziałach                               |
| `src/layout/`              | wygląd: strona tytułowa, marginesy, nagłówki, fonty, indeks     |

## Pisanie rozdziałów

Każdy rozdział zaczyna się od

```typst
#import "/src/layout/commands.typ": *
```

i może korzystać z poleceń:

| Polecenie                          | Do czego                                                     |
| :--------------------------------- | :----------------------------------------------------------- |
| `#pinyin[Liùzǔ Tánjīng]`           | transkrypcja pinyin: kursywa, bez przenoszenia               |
| `#nazwisko[Dàjiàn Huìnéng]`        | nazwisko w transkrypcji: bez przenoszenia                    |
| `#toponim[Guǎngdōng]`              | nazwa miejsca w transkrypcji: bez przenoszenia               |
| `#ja[道元禅師]`, `#ko[선]`          | tekst japoński, koreański (chiński nie wymaga polecenia)     |
| `#longquote[...]`                  | dłuższy cytat w osobnym akapicie                             |
| `#verse-pair([...], [...])`        | wiersz w oryginale obok przekładu                            |
| `#ibid`                            | „(Ibidem).” po powtórzonym cytowaniu                         |
| `#anchor<etykieta>`                | miejsce, do którego można odesłać                            |
| `#pageref(<etykieta>)`             | numer strony tego miejsca: `na str. #pageref(<DingHui>)`     |
| `#idx("termin")`                   | pojedynczy wpis w indeksie                                   |

Cytowanie: `@mcrae-2004[s. 62]` daje „(McRae, 2004, s. 62)”, kilka cytowań
obok siebie łączy się w jeden nawias. `#cite(<mcrae-2004>, form: "prose",
supplement: [s. 62])` daje „McRae (2004, s. 62)”. Klucze są w
`src/bibliography.yml`.

## Indeks

Indeks powstaje sam: każdy `pattern` z `src/index.toml` jest wyszukiwany w
rozdziałach, a każde trafienie dodaje `entry` z numerem strony. Wielkość liter
ma znaczenie (`Sutra` ≠ `sutra`); kropka zastępuje dowolną literę, co pozwala
objąć odmianę (`Hongren.` łapie „Hongrena”). Opis składni jest na początku
pliku. `mise run index-report` pokazuje wzorce, które nic nie znajdują, i
miejsca, które różnią się od wzorca tylko wielkością liter.

## Asystent AI

`AGENTS.md` (i `CLAUDE.md`) określają zasady dla asystentów AI: mogą zmieniać
wygląd, bibliografię i indeks, ale nigdy tekstu w `src/chapters/`. Hooki w
`.claude/` i `.agents/` tego pilnują.
