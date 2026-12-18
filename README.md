# J2-résumé

> An opinionated workflow to produce different versions of a Curriculum Vitae (résumé) document allowing different localisations, templates, styles and formats without having to mantain them all.

### Example

If you want to take a look at a potential final result, [my CV](http://avivace.com/cv.pdf) is built using this tool.

## Why

- **You maintain only the data.** Your CV is one JSON (or YAML) file. J2-résumé takes care of everything else: layout, typography, page breaks.
- **A clean, professional look**, in three layouts that render the same data.
- **Readable by ATS tools.** Every word is real, selectable text in embedded Unicode fonts, under standard section headings, with no hyphenation and each entry's dates right before it in the text order. For the strictest applicant tracking systems, use the single-column layout.
- **Easy for agents and scripts.** A single structured file with a documented set of fields: an AI agent or a script can add a job, reorder entries or tailor the skills for an application without touching any LaTeX.

## Layouts

Three templates render the same data:

| Layout | Template | Build |
|---|---|---|
| Timeline: two columns, dates on a timeline | `template-timeline.tex` | `make timeline` |
| Single column | `template-redinter.tex` | `make pdf` |
| Plain (pdfLaTeX) | `template-nonfancy.tex` | `make base-pdf` |

Every target reads `data.json`, or any file given with `DATA=` (a `.yaml` or `.yml` file is read as YAML). `data.json` and `data.yaml` are ignored by git, so your own data stays local. To try a layout with the example data:

```bash
make timeline DATA=sample.json
```

<img src=".meta/timeline_sample.png" alt="timeline layout preview">

What the timeline layout does with the data:

- consecutive roles at the same company and location (or degrees at the same school and location) are grouped: the company is printed once, the roles sit closer together and the later ones get a smaller grey dot;
- `period` is split on `--` into the two dates of the left column; an empty end date prints *present*; education and certifications show only the last date;
- each section (publications, languages, education, certifications, open source, projects) and each optional field (`photo`, `intro`, `skills`, `latest_url`, ...) appears only if it is in the data;
- page breaks never split a bullet point, a skills line or an entry's header from its text.

### Data fields

`sample.json` uses every field the templates know about, and [`schema.json`](schema.json) describes them all as a JSON Schema, for editors, agents and checks (`uvx check-jsonschema --schemafile schema.json data.yaml`). The same fields work in YAML, where LaTeX needs no extra escaping:

```yaml
work:
  - position: API Developer
    company: Arcadia City Administration
    url: https://example.org
    location: Gallifrey
    period: 01/2453 --
    description: |
      Public APIs for the Law of Gallifrey.
      \begin{itemize}
      \item Psychic paper authentication.
      \end{itemize}
```

| Field | Used for |
|---|---|
| `name`, `email`, `website`, `github`, `address`, `phone` | header; `github` also links the open source section |
| `photo` | optional image file, shown round next to the name |
| `intro` | paragraph under the header |
| `work[]`: `position`, `company`, `url`, `location`, `field`, `period`, `description`, `skills` | professional experience: `company`, linked to `url` and followed by `location`; `field` is the small label on the right |
| `publications[]`: `title`, `url`, `venue`, `year`, `abstract`, `note` | selected publications |
| `languages[]`: `name`, `level` | `level` is a CEFR level (`A1` ... `C2`) or `native`; the timeline shows it as dots |
| `education[]`, `certifications[]`: `title`, `field`, `school`, `location`, `period`, `subtitle`, `thesis` | education and certifications: `school`, followed by `location` |
| `open_source[]`, `selected_projects[]`: `name`, `tech`, `period`, `description` | projects; `period` is optional |
| `hobbies` | plain layout only |
| `latest_url` | a note on the last page pointing to the latest version |

Text fields are LaTeX, so they can contain `\href`, `\textbf`, lists and so on. Two macros are available in every template:

- `\company{...}`, the look of company names, which the templates give to `company`;
- `\cvlabel{...}` for small labels inside the text, e.g. `\cvlabel{Thesis}: ...`.

Data written for older versions, with company and location in one `place` field, still renders as before.

## Architecture

```mermaid
flowchart TB
    subgraph source["Data source"]
        schema["Résumé JSON Schema"]
        data[("Résumé JSON data")]
        editor["JSON editor"]
    end
    schema -. validates .- data
    editor -- visually editable --> data

    subgraph prep["Preprocessing and template rendering"]
        tex_tpl[/"TeX/J2 templates<br>timeline, single column, plain"/]
        pandoc_tex["pandoc<br>escape/preprocess markdown to tex"]
        tex_render["Jinja2 render<br>(TeX env)"]
        pandoc_html["pandoc<br>escape/preprocess markdown to html"]
        vue[/"VueJS template component"/]
        bulma["bulma CSS framework"]
        md_tpl[/"markdown/J2 template"/]
        md_render["Jinja2 render<br>(MD env)"]
    end

    subgraph render["Rendering"]
        xelatex["XeLaTeX<br>(pdfLaTeX for the plain layout)"]
        webpack["webpack build"]
        pandoc_out["pandoc"]
    end

    data -- local or API access --> pandoc_tex
    data --> pandoc_html
    data --> md_render

    tex_tpl --> tex_render
    pandoc_tex --> tex_render
    tex_render --> xelatex
    xelatex --> pdf(["LaTeX PDF render"])

    pandoc_html --> vue
    vue --> webpack
    bulma --> webpack
    webpack --> web(["Web responsive page"])

    md_tpl --> md_render
    md_render --> pandoc_out
    pandoc_out --> docx(["Office Word docx"])
    pandoc_out --> html(["plain HTML5"])
```


## Goals

- Logically and practically separate templates/tools and data source;
- Have an agnostic data source (JSON) and edit ONLY that when updating the informations (API access to a remote endpoint exposing a compliant JSON is trivially implementable, too);
- Have data source compliant and validated against a formal specification or schema ([`schema.json`](schema.json), a JSON Schema; possibly the JSON-Resume specification too). Templates must respect this schema too;
- Allow a sane versioning of both the data source and templates, separately;
- Easily update and version the data source using a text editor or a (visual) JSON editor;
- Keep the hybrid Jinja2 templates clean and similar to their plain format versions (that's why a LuaLaTeX solution was scraped).

## How the code looks like

This is your *JSON data source*:

```json

{
    [...]
    "name": "Maximilian Mustermann",
    "address": "Wien, Austria",
    "age": "44",
    "phone": "(+43) 231 7484174 ",
    "website": "https://maxmusterman.com",
    "github": "https://github.com/maxmusterman",
    "email": "max@mustermann.at",
    [...]
    "education": [
        {
            "title":"Bachelor's Degree",
            "field":"Engineering Science",
            "school":" Technical University of Munich",
        },
        {
            "title":"Master of Science",
            "field":"Computational Science and Engineering",
            "school":"Vienna University of Technology",
        }
    ],
    "work": [
        {
            "position": "API Developer",
            "company": "Time Lord Academy",
            "location": "Mount Cadon",
            "field": "Untempered Schism",
            "period": "453 -- Present",
            "description": "Protecting the ancient Law of Gallifrey exposing time-travel-as-a-service. Implementing psychic paper proof authentication protocol."
        }
    ]
}
```

### LaTeX

This is how a Jinja2-templated LaTeX document looks like:

```tex
[...]
\begin{document}

\jv{data.name}

\address{ 
\href{\jv{data.website}}{\jv{data.website[8:]}}\\ 
\href{\jv{data.github}}{\jv{data.github[8:]}}\\
\jv{data.email}\\ 
} % Your address 2

\address{
\jv{data.address} \\
\jv{data.age} years old\\
\jv{data.phone}
}

\jb{ for edu in data.education }
    {\sl \jv{edu.school}} \hfill \jv{edu.period} \\ 
    {\sbb \jv{edu.title}}, \jv{edu.field} \\
\jb{ endfor }


\jb{ for experience in data.work }
    {\sl \company{\jv{experience.company}}, \jv{experience.location} } \hfill \jv{experience.period}\\
    {\sbb \jv{experience.position} } \hfill \jv{experience.field}}\vspace{4pt} \\
    \small{\textcolor{darkgray}{
    \jv{experience.description}
    }
\jb{ endfor }

[...]
```

Basically, a clean TeX file with some Jinja2 syntax inside the `\jb` and `\jv` special tags.

We plug those two and we get a fancy LaTeX render, obtaining:

<img src=".meta/pdf_sample.png" alt="latex preview">

### React/Vue

Recent tools have native support for plugging JSON data.
E.g. on a Vue component:

```
<title>{{ name }} résumé</title>
Name: {{ name }}
Address: {{ address }}
Age: {{ age }}
Phone: {{ phone }}
Website: {{ website }}
GitHub: {{ github }}
Email: {{ email }} 

<subtitle> Education </subtitle>
<template v-for="degree in education">
    <h3>{{ degree.title }}</h3>
    <subtitle>{{ degree.school }}<br>
    <i>{{ degree.field }}</i></subtitle>
</template>
```

## Build

### Requirements

- a TeX distribution
- XeLaTeX
- Python3

On Debian:

```bash
sudo apt install texlive-base pandoc python3 python3-jinja2 python3-yaml texlive-xetex texlive-latex-extra texlive-pictures texlive-fonts-extra fonts-roboto
```

On Fedora:

```bash
sudo dnf install texlive-collection-fontsrecommended texlive-xetex texlive-latex texlive-collection-latexextra texlive-titlesec 'tex(datetime.sty)' 'tex(eu1enc.def)' 'tex(polyglossia.sty)'
sudo dnf install google-roboto-fonts.noarch texlive-roboto 'tex(tcolorbox.sty)' 'tex(needspace.sty)' 'tex(ragged2e.sty)' 'tex(changepage.sty)' 'tex(pgf-blur.sty)'
```

The single-column and timeline layouts use Roboto (Regular, Medium, Thin) and Roboto Mono. PyYAML (`python3-yaml`, `python3-pyyaml` on Fedora) is only needed for YAML data.

### LaTeX workflow

```bash
cp sample.json data.json   # then edit data.json
make timeline              # or: make pdf, make base-pdf
```

which runs, for example:

```bash
python3 j2tex.py -i data.json -t template-timeline.tex -o resume-timeline.tex
xelatex resume-timeline.tex
```

## TODO

- [x] Résumé JSON schema ([`schema.json`](schema.json))
- [ ] Example Vue template for the web workflow
- [ ] Example MD/HTML5 template for the pandoc workflow
- [ ] pandoc preprocessor to allow Markdown in the field of the json, then preprocess to the target language in each workflow.

## Related projects

If you wish to remain sane, something like [pandoc-resume](https://github.com/mszep/pandoc_resume) could fit your use-case with less effort (BUT it doesn't provide a serialized data source, it's markdown).

## License

J2-résumé is free software, released under the [GNU General Public License v3.0](LICENSE).

## References

Various resources, links and threads examined for the project.

- [How to loop over the JSON object / list?](https://tex.stackexchange.com/questions/489417/how-to-loop-over-the-json-object-list)
- [Error as I try to read and display the results from JSON file](https://tex.stackexchange.com/questions/489395/error-as-i-try-to-read-and-display-the-results-from-json-file/489397#489397)
- [API JSON in Latex](https://tex.stackexchange.com/questions/272401/api-json-in-latex)
- [jq json processor](https://stedolan.github.io/jq/manual/)
- [Transform a JSON file into a formated Latex](https://groups.google.com/forum/#!topic/pandoc-discuss/VBHwMj6IVOY)
- [How to iterate over a comma separated list?](https://tex.stackexchange.com/questions/159118/how-to-iterate-over-a-comma-separated-list)
- [Why choose LuaLaTeX over XeLaTeX?](https://tex.stackexchange.com/questions/126206/why-choose-lualatex-over-xelatex)
- [Considerations when migrating from XeTeX to LuaTeX?](https://tex.stackexchange.com/questions/23598/considerations-when-migrating-from-xetex-to-luatex)
