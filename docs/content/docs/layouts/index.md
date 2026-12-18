---
title: Layouts
summary: Three templates render the same data, from a two-column timeline to a plain single column.
weight: 2
cover:
  image: timeline_sample.png
  alt: The timeline layout, filled with the example data
  hiddenInSingle: true
---

All three templates read the same JSON, so switching layout is just a different `make` target.

| Layout | Template | Build |
|---|---|---|
| Timeline | `template-timeline.tex` | `make timeline` |
| Single column | `template-redinter.tex` | `make pdf` |
| Plain (pdfLaTeX) | `template-nonfancy.tex` | `make base-pdf` |

## Timeline

Two columns: the dates sit in the left column, on a vertical timeline, and everything else in the right one.

![The timeline layout](timeline_sample.png)

- Consecutive roles at the same company and location (or degrees at the same school and location) are grouped: the company is printed once, the roles sit closer together and the later ones get a smaller grey dot.
- `period` is split on `--` into the two dates of the left column; an empty end date prints *present*. Education and certifications show only the last date.
- Languages are shown with their CEFR level and a six-dot meter.
- Sections and optional fields only appear when they are in the data.
- Page breaks never split a bullet point or a skills line, and never leave an entry's header alone at the bottom of a page.

## Single column

The same typography in one column, with the dates on the right.

![The single-column layout](pdf_sample.png)

## Readable by ATS tools

All layouts produce real, selectable text in embedded Unicode fonts, under standard section headings (*Professional experience*, *Education*, ...), with no hyphenation. In the text order, each entry's dates come right before its company and title. For the strictest applicant tracking systems, use the single-column layout: its text reads top to bottom with no columns at all.

## Plain

A minimal pdfLaTeX version without custom fonts, useful when a plain document is required.
