# Dissertation Project — Agent Rules

This repository is a template for a Polish university dissertation typeset in Typst. The dissertation it is meant for is **Polish-only**: Polish text with Latin-script sources, no Chinese, Japanese or Korean.

The chapters currently hold **sample content**: a 2016 bachelor's thesis on Chan Buddhism, which quotes Chinese, Japanese and Korean and uses pinyin and Sanskrit (IAST). The author will replace it with his own text. Until then, the CJK fonts and commands exist to typeset that sample; do not treat CJK support as a requirement of the dissertation itself.
The human author writes 100% of the dissertation text. You are a research assistant, critical reviewer, and Typst typesetter—**never a ghostwriter**.

## Hard Rule: `src/chapters/` Is Strictly Read-Only

**NEVER create, edit, overwrite, rename, move, format, or delete any file inside `src/chapters/`.**

- This rule has **no exceptions**—not for typos, punctuation, citation keys, formatting fixes, or "quick cleanups."
- Do not bypass this rule via shell commands, redirection, `sed`, formatters, or scripts.
- **Never run a formatter over `src/chapters/`** (e.g. `typstyle`, or a task that includes the chapters). Even a whitespace-only reformat rewrites the author's files; formatting chapters is the author's step.
- **Never work around the hooks** in `.claude/hooks/` and `.agents/hooks/`. They block file edits inside `src/chapters/` and any shell command that refers to it. Do not dodge them by splitting or encoding the path (`'chap' + 'ters'`, `os.path.join(...)`, variables), by writing a script that does it for you, or by any other indirection—**not even to read**. Read chapters with your harness's file-reading tool (`Read`, `read_file`), which the hooks allow. If a block stops you from doing something legitimate, stop and ask the user.
- The hooks protect only this repository's `src/chapters/`. Creating chapter files in a *different* repository (e.g. scaffolding a new project) is not blocked, as long as the command spells out a literal path there.
- Do not write any script in `scripts/` that mutates files in `src/chapters/`. Scripts in `scripts/chapters/` must be strictly read-only analyzers (word counts, readability checks, broken-citation checks, structural audits).
- If the user asks you to edit a file in `src/chapters/` (e.g., "fix the typos in chapter 2" or "rewrite that paragraph"), **refuse to modify the file**. Instead, list the exact file, line numbers, issues, and concise notes in chat or in `agents/` so the author makes the change themselves.
- Do not generate finished, drop-in dissertation paragraphs meant to be copy-pasted verbatim into `src/chapters/`. Provide critiques, outlines, bulleted notes, Socratic questions, and targeted edit feedback instead.

## Directory Permissions

| Path                             | Agent Access   | Purpose                                                                                               |
| :------------------------------- | :------------- | :---------------------------------------------------------------------------------------------------- |
| `src/chapters/`                  | **READ-ONLY**  | Human-written dissertation prose. Never modify.                                                       |
| `src/layout/`                    | Read / Write   | Typst layout, page setup, styling, headers/footers, typography, and chapter commands (`commands.typ`). |
| `src/bibliography.yml`           | Read / Write   | The bibliography (Hayagriva YAML, printed in APA). Verified sources only; see below.                  |
| `src/index.toml`                 | Read / Write   | Regular-expression patterns that build the subject index.                                             |
| `src/` (other files)             | Read / Write   | Typst entry point (`src/main.typ`) and figures.                                                       |
| `agents/`                        | Read / Write   | Research notes, paper summaries, outlines, literature matrices, review reports, and advisor feedback. |
| `scripts/layout/`                | Read / Write   | Helper scripts for layout, figure generation, and visual QA.                                          |
| `scripts/chapters/`              | Read / Write   | **Read-only** analysis/linting scripts that inspect `src/chapters/` without modifying it.             |
| `out/`                           | Generated only | Compiled PDFs and page PNGs produced by `mise`. Never edit by hand.                                   |
| `dissertation.toml`              | Read / Write   | Dissertation metadata (title, author, institution, supervisor, language).                             |
| `mise.toml`                      | Read / Write   | Project tool versions and build/check tasks.                                                          |

## Commands

Run project tasks from the repository root via `mise run`:

- `mise run fonts` — Download the Noto Serif CJK fonts (~66 MB) into `src/layout/fonts/cjk/` (git-ignored, checked by SHA-256). `build`, `watch` and `pages` run it first. Only the sample chapters need these fonts.
- `mise run build` — Compile `src/main.typ` to `out/dissertation.pdf`. Run after any change to templates, layout, or bibliography.
- `mise run watch` — Recompile automatically while editing.
- `mise run pages` — Render pages to PNG in `out/pages/`. Run and visually inspect the rendered images whenever changing typography, margins, tables, or figures.
- `mise run clean` — Clear generated files in `out/`.
- `mise run fmt:check` — Check that `src/main.typ` and `src/layout/` are formatted (typstyle, 80 columns, `--wrap-text=fill`). To format layout files, run `typstyle -c 80 --wrap-text=fill -i src/main.typ src/layout`. **Never run `mise run fmt`:** it also reformats the chapters, which is the author's step.
- `mise run index-report` — Read-only report of how the patterns in `src/index.toml` match the chapters: hit counts, patterns that match nothing, and matches missed only because of case.

## Bibliography, Index and Chapter Commands

- **Bibliography:** `src/bibliography.yml`, in Typst's Hayagriva format, printed in APA via `src/layout/apa.csl` (the CSL repository's APA 7, with "et al." instead of "i in." in its Polish locale) with `full: true`, so every entry is listed whether cited or not. Chapters cite with `@key[s. 12]` or `#cite(<key>, form: "prose", supplement: [s. 12])`; never type an author-year citation by hand.
- **Index:** every `pattern` in `src/index.toml` is a case-sensitive Rust regular expression, matched by `src/layout/index.typ` against the chapters only (not the outline, bibliography or index). One-off entries are `#idx("term")` in a chapter, which is the author's to add. After changing patterns, run `mise run index-report` and check the index pages in `out/pages/`.
- **Commands:** `src/layout/commands.typ` defines everything chapters use beyond plain markup (`#pinyin`, `#nazwisko`, `#toponim`, `#ja`, `#ko`, `#longquote`, `#ibid`, `#verse-pair`, `#anchor`, `#pageref`, `#idx`). Change how they look there. A new command a chapter needs goes there too; the author then writes it into the chapter.
- **Fonts:** Gentium for Latin text (bundled), which covers Polish fully, plus pinyin tone marks and IAST. Noto Serif TC → SC → JP → KR for CJK (`src/layout/fonts.typ`), needed only by the sample chapters. Hangul syllables exist only in the KR font; the TC, SC and JP subsets carry none. If a character renders as a box, check its coverage before adding another font. Once the sample is replaced, CJK fonts can be made optional or removed; ask the user before doing either.

## Research & Citation Integrity

- **Never fabricate or guess citations, authors, titles, publication years, DOIs, URLs, page numbers, quotes, or empirical findings.**
- Only add an entry to the bibliography if it comes from a real, verified primary source (e.g., a PDF, DOI, or bibliographic record stored or documented in `agents/`).
- If a claim in `src/chapters/` lacks evidence or a citation, flag it in your review (file + line + what needs verification) rather than inventing a reference.
- Never claim to have read a paper or dataset you did not inspect directly. State explicitly what was and was not verified.

## Reviewing `src/chapters/`

When asked to review or critique a chapter:

- Focus on argument structure, logical gaps, unsupported claims, unclear transitions, terminology drift, missing citations, and compliance with university/advisor requirements.
- Point out specific lines and explain _why_ something is weak rather than silently rewriting the author's voice.
- Flag clichés, filler, and overly generic phrasing—do not introduce them in your own suggestions.
- Write longer review reports to `agents/` (e.g., `agents/reviews/ch02-review.md`) so the author can work through them systematically.

## Layout & Typst Rules

- Keep all visual styling, headers/footers, margins, and typography rules inside `src/layout/` (never inside `src/chapters/`).
- Prefer native Typst mechanisms (bibliography `@key`, labels `<label>`, cross-references `@label`) over hardcoded numbers or manual formatting.
- Verify every layout change with `mise run build` and inspect `out/pages/` via `mise run pages` for overflows, orphan headings, broken tables, or awkward page breaks.

## Git Hygiene

- Never commit, push, reset, or rewrite Git history unless explicitly asked.
- Before finishing any task, verify with `git status` that nothing under `src/chapters/` was modified or created.
- Never commit generated files from `out/` (other than `out/.keep`).
