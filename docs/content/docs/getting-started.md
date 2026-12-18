---
title: Getting started
summary: Install the requirements, copy the example data and build your first PDF.
weight: 1
---

## Requirements

- a TeX distribution with XeLaTeX
- Python 3 with Jinja2 (and PyYAML, only for YAML data)
- the Roboto fonts (Regular, Medium, Thin) and Roboto Mono

On Debian:

```bash
sudo apt install texlive-base python3 python3-jinja2 python3-yaml texlive-xetex \
  texlive-latex-extra texlive-pictures texlive-fonts-extra fonts-roboto
```

On Fedora:

```bash
sudo dnf install texlive-collection-fontsrecommended texlive-xetex texlive-latex \
  texlive-collection-latexextra texlive-titlesec 'tex(datetime.sty)' 'tex(eu1enc.def)' \
  'tex(polyglossia.sty)' google-roboto-fonts.noarch texlive-roboto 'tex(tcolorbox.sty)' \
  'tex(needspace.sty)' 'tex(ragged2e.sty)' 'tex(changepage.sty)' 'tex(pgf-blur.sty)'
```

## Build the example

```bash
git clone https://github.com/avivace/j2-resume
cd j2-resume
make timeline DATA=sample.json
```

This writes `resume-timeline.pdf`, the [timeline layout]({{< ref "layouts.md" >}}) filled with the example data.

## Use your own data

You only maintain this one file; the templates do the rest.

```bash
cp sample.json data.json
```

Edit `data.json` (see the [data format]({{< ref "data.md" >}})), by hand or with the help of an AI agent, then build any layout:

```bash
make timeline   # resume-timeline.pdf
make pdf        # resume.pdf, single column
make base-pdf   # base-resume.pdf, plain
```

Prefer YAML? Keep the same fields in `data.yaml` and build with `make timeline DATA=data.yaml`.

`data.json` and `data.yaml` are ignored by git, so your own data never ends up in a commit.
