---
title: Data format
summary: Every field the templates use, the JSON Schema that describes them, and the two LaTeX macros available in the text.
weight: 3
---

Your CV is a single JSON or YAML file, and it is the only thing you maintain. [`sample.json`](https://github.com/avivace/j2-resume/blob/master/sample.json) uses every field the templates know about: start from a copy of it. (Its last project is a tribute to *Heaven Sent*.)

| Field | Used for |
|---|---|
| `name`, `email`, `website`, `github`, `address`, `phone` | header; `github` also links the open source section |
| `photo` | optional image file, shown round next to the name |
| `intro` | paragraph under the header |
| `work[]`: `position`, `company`, `url`, `location`, `field`, `period`, `description`, `skills` | professional experience: `company`, linked to `url` and followed by `location`; `field` is the small label on the right |
| `publications[]`: `title`, `url`, `venue`, `year`, `abstract`, `note` | selected publications |
| `languages[]`: `name`, `level` | `level` is a CEFR level (`A1` … `C2`) or `native` |
| `education[]`, `certifications[]`: `title`, `field`, `school`, `location`, `period`, `subtitle`, `thesis` | education and certifications: `school`, followed by `location` |
| `open_source[]`, `selected_projects[]`: `name`, `tech`, `period`, `description` | projects; `period` is optional |
| `hobbies` | plain layout only |
| `latest_url` | a note on the last page pointing to the latest version |

Only `name` is required; a job also needs its `position` and `period`. Every other field and section is optional: each layout leaves out what isn't there.

## Text is LaTeX

Text fields go into the document as they are, so they can use any LaTeX: links, emphasis, lists.

```json
{
    "position": "API Developer",
    "company": "Arcadia City Administration",
    "url": "https://example.org",
    "location": "Gallifrey",
    "period": "01/2453 -- ",
    "description": "Public APIs for the Law of Gallifrey.\n\\begin{itemize}\n\\item Psychic paper authentication.\n\\end{itemize}"
}
```

The same entry in YAML, where LaTeX needs no extra escaping:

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

Two macros are defined in every template:

- `\company{...}`, the look of company names, which the templates give to `company`;
- `\cvlabel{...}` for small labels inside the text, e.g. `\cvlabel{Thesis}: ...`.

Data written for older versions, with company and location in one `place` field (`place: \company{Arcadia City Administration}, Gallifrey`), still renders as before.

## Schema

[`schema.json`](https://github.com/avivace/j2-resume/blob/master/schema.json) is a [JSON Schema](https://json-schema.org/) of every field above. Editors use it to complete field names and flag typos, and agents can read it to know what a CV can contain. `sample.json` points to it with its `$schema` field; in a YAML file, make this the first line:

```yaml
# yaml-language-server: $schema=https://raw.githubusercontent.com/avivace/j2-resume/master/schema.json
```

To check a file from the command line, with [check-jsonschema](https://check-jsonschema.readthedocs.io/):

```bash
uvx check-jsonschema --schemafile schema.json data.yaml
```

## Editing with agents and scripts

Because the whole CV is one structured file with a documented set of fields and a schema, it is easy to change programmatically. An AI agent can add a new job, reorder entries or tailor the skills for an application, and a script can merge data from elsewhere, all without touching any LaTeX. Rebuild the PDF and the layout adapts.
