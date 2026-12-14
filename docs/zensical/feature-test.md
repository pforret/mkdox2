---
title: Feature test
description: One page that uses every Markdown extension and plugin feature of the mkdox2 templates
tags:
  - test
  - zensical
---

# Feature test

This page uses every Markdown extension and plugin feature that the mkdox2 templates enable, so one
build (or `mkdox2 print docs/zensical/feature-test.md`) shows what works. Each section names the
extension or plugin it needs. When a feature shows up as raw Markdown, that extension is missing from
`zensical.toml` / `mkdocs.yml`.

Look for the `*_OK` markers: each one should appear rendered, not as source.

## Basic Markdown

Paragraph with **bold**, *italic*, `inline code` and a [link to the compatibility page](compatibility.md).

1. Ordered item
2. Second item
    - nested bullet
    - another one

| Feature | Status  | Marker   |
|---------|:-------:|----------|
| Table   | ✔       | TABLE_OK |
| Align   | center  | right    |

---

## Emoji: `pymdownx.emoji` (twemoji)

:smile: :rocket: :material-check-circle: :fontawesome-brands-github: :octicons-heart-16: EMOJI_OK

## Admonitions: `admonition` + `pymdownx.details`

!!! note "Note ADMONITION_OK"
    A plain admonition with a custom title.

!!! warning
    Default title (Warning).

??? tip "Collapsed (click to open) DETAILS_OK"
    Hidden content COLLAPSED_OK, expanded when printed.

???+ example "Open by default"
    Starts expanded.

!!! info inline end "Inline"
    Floats to the right of the next paragraph.

Text next to the inline admonition. Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do
eiusmod tempor incididunt ut labore et dolore magna aliqua.

## Callouts: `callouts` plugin (GitHub/Obsidian style)

> [!NOTE]
> GitHub-style callout CALLOUT_OK.

> [!WARNING] Custom title
> Needs the `callouts` plugin (templates only, not this repo's `mkdocs.yml`).

## Content tabs: `pymdownx.tabbed` (alternate_style)

=== "Tab one"

    TAB1_OK

=== "Tab two"

    TAB2_OK

    ```bash
    mkdox2 print docs/zensical/feature-test.md
    ```

## Code: `pymdownx.superfences` (+ highlight)

```python title="example.py" linenums="1" hl_lines="2"
def hello(name: str) -> str:
    return f"Hello {name}"  # CODE_OK

print(hello("Zensical"))
```

```bash
./mkdox2.sh -Z local build
```

## Mermaid: `pymdownx.superfences` custom fence

Diagrams are drawn in the browser by Mermaid (loaded from the internet).

```mermaid
graph LR
  A[Markdown] --> B{Zensical}
  B -->|build| C[HTML]
  B -->|print| D[PDF]
  C --> E[MERMAID_OK]
```

```mermaid
sequenceDiagram
  participant U as User
  participant M as mkdox2
  participant Z as Zensical
  U->>M: mkdox2 print
  M->>Z: build
  Z-->>M: site/
  M-->>U: pdf/ SEQUENCE_OK
```

## Inline formatting: `pymdownx.caret`, `mark`, `tilde`, `keys`, `critic`

- Caret: ^^INSERTED_OK^^ and super^script^
- Mark: ==MARKED_OK==
- Tilde: ~~DELETED_OK~~ and sub~script~
- Keys: ++ctrl+alt+del++ and ++cmd+shift+p++ KEYS_OK
- Critic: {++added CRITIC_OK++} {--removed--} {~~old~>new~~} {==highlighted==}{>>a comment<<}

## Task list: `pymdownx.tasklist` (custom_checkbox)

- [x] Done item TASKLIST_OK
- [ ] Open item
    - [x] Nested done

## Definition list: `def_list`

Zensical
:   Static site generator from the Material for MkDocs team. DEFLIST_OK

mkdox2
:   Bash wrapper around Zensical.

## Abbreviations: `abbr`

The PDF is made from HTML. Hover over the abbreviations ABBR_OK.

*[PDF]: Portable Document Format
*[HTML]: HyperText Markup Language

## Footnotes: `footnotes`

A sentence with a footnote[^1] and another one[^note].

[^1]: The first footnote FOOTNOTE_OK.
[^note]: A named footnote.

## Attributes: `attr_list` + `md_in_html`

[A button](compatibility.md){ .md-button .md-button--primary } ATTR_OK

<div class="grid cards" markdown>

- :material-file-document: **Card one**

    Markdown inside HTML MD_IN_HTML_OK

- :material-printer: **Card two**

    `mkdox2 print`

</div>

## Image: `glightbox` plugin (click to zoom)

![mkdox icon](../icon/android-chrome-192x192.png){ width="96" } IMAGE_OK

## Snippets: `pymdownx.snippets`

The line below should show the content of `VERSION.md` (a version number), not the include line.
Paths are relative to the folder `mkdox2` runs in (the snippets `base_path`, default `.`). It expands
with this repo's `mkdocs.yml`; with the templates' `zensical.toml` and Zensical 0.0.74 an include
stayed raw in an earlier test.

--8<-- "VERSION.md"

## Heading anchors: `toc` (permalink)

Hover over any heading: a ¶ permalink appears TOC_OK.

## Tags: `tags` plugin

This page's front matter has the tags `test` and `zensical`; with the `tags` plugin they show above
the title TAGS_OK.
