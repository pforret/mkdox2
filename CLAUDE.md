# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

**mkdox** — Bash wrapper for Zensical/Material, run via a local Zensical install or Docker. Manages creation, serving, building, and content management of documentation sites.

Built on the **bashew** framework (pforret/bashew). Single-script architecture: `mkdox2.sh` (~1370 lines).

## Commands

```bash
# Run tests (requires bash_unit: brew install bash_unit)
./tests/run_tests.sh

# Lint
shellcheck mkdox2.sh

# Run the tool
./mkdox2.sh new <name>        # Create new project from template
./mkdox2.sh serve              # Dev server with hot-reload (local zensical or Docker)
./mkdox2.sh build              # Build static HTML (local zensical or Docker)
./mkdox2.sh -Z docker build    # Force the engine: auto (default) | local | docker
./mkdox2.sh install            # Install/upgrade Zensical locally (uv tool, pipx fallback)
./mkdox2.sh print docs/x.md    # Build, then save pages as A4 PDFs in pdf/ (file, folder, or all of docs/)
./mkdox2.sh post               # Create blog post (interactive)
./mkdox2.sh toc                # Generate table of contents
./mkdox2.sh -R -T toc          # Recursive tree TOC
./mkdox2.sh -H 3 recent        # Recently modified pages
```

## Architecture

### mkdox2.sh structure

- **Lines 33-59**: CLI option declarations via `Option:config()` — declarative flag/option/param definitions
- **Lines 65-382**: `Script:main()` — action dispatcher with 12 commands: `new`, `serve`, `build`, `print`, `post`, `images`, `recent`, `toc`, `install`, `check`, `env`, `update`
- **Lines 388-417**: Helper functions (`derive_port`, `find_md_title`, `find_md_short`)
- **Lines 420+**: Bashew framework layer — namespaced utility functions (`IO:*`, `Str:*`, `Os:*`, `Tool:*`, `Script:*`, `Option:*`)

### Key patterns

- **Namespaced functions**: `IO:print`, `Str:slugify`, `Os:require`, etc.
- **Zensical engine**: `new`, `serve` and `build` run Zensical through `Zensical:engine` / `Zensical:run`. `-Z|--ENGINE auto` (default) uses a local `zensical` on the PATH, else the `pforret/mkdox-zensical` container; `local`/`docker` force one. Docker is only required for the Docker engine. `Zensical:build` (config detection + engine + build) is shared by `build` and `print`
- **PDF export**: `print` maps `docs/a/b.md` → `site/a/b/index.html` (`index.md` → `site/a/index.html`), prints an A4 copy (`_mkdox2_print.html`, removed afterwards) with headless Chrome found by `Chrome:find` (`-C` overrides) to `pdf/a/b.pdf`. Header/footer are CSS `@page` margin boxes (Chrome 131+) filled from `Config:value site_name|copyright|site_url` (top-level keys of `zensical.toml`/`mkdocs.yml`) through `Print:css_text` (entities decoded, tags stripped, quotes escaped). They use `var(--md-text-font)` (set on `:root`) and `var(--md-primary-fg-color)` (header 10pt bold, footer 8pt; `padding:0 12pt` = Material's `.md-content__inner` side margin, so they line up with the text, since `rem` in margin boxes does not resolve to the page's 15pt root); Material sets the colour on `<body data-md-color-*>`, which margin boxes do not inherit from, so those attributes are copied onto `<html>` in the print copy
- **Template system**: each folder in `templates/` (with a one-line `description.txt`) uses `{PLACEHOLDER}` variables substituted via awk. `mkdox2 new` without `-B` shows a fixed menu from the `menu_templates` array in the `new)` action: `simple` (default on Enter), `with_blog`, `karpathy_wiki`. The other template (`dev_project`) only via `-B <name>`. Retired templates (`ai_employee`, `committee`) are archived in `templates_old/` and cannot be used. The template is chosen and checked before any folder is created or Docker runs
- **Config detection**: prefers `zensical.toml` (TOML), falls back to `mkdocs.yml` (YAML) for backward compatibility
- **Strict mode**: `set -uo pipefail` with trap-based error reporting
- **.env override**: Environment variables in `.env` override all option defaults

### Docker image

The Docker image `pforret/mkdox-zensical` (extends `zensical/zensical` with third-party plugins) is managed in `docker/`. Its tags follow the Zensical version, not `VERSION.md`: each push publishes `:latest` and `:<zensical version>` (e.g. `:0.0.74`), multi-arch (linux/amd64 + linux/arm64).

- `docker/Dockerfile` — image definition; pins `FROM zensical/zensical:<version>` (bump the Zensical version here)
- `docker/push_docker.sh` — `docker buildx` multi-arch build (via a `docker-container` builder `mkdox-builder`, created on first run) and push to Docker Hub; reads the tag from the `FROM` line
- Local test without pushing: `cd docker && docker buildx build --pull --platform linux/arm64 -t mkdox-zensical:test --load .`, then `mkdox2 -D mkdox-zensical:test ...`

### Templates vs docs

- `templates/` — Minimal docs content used by `mkdox new` to scaffold new projects
- `docs/` — Documentation for this repository itself

### Template placeholders

`{SITE_NAME}`, `{SITE_URL}`, `{REPO_URL}`, `{USERNAME}`, `{CREATION_DATE}`, `{CREATION_YEAR}`

## Dependencies

- Docker (for serve/build/new, unless Zensical is installed locally: `mkdox2 install`)
- bash 4.0+, awk, git
- bash_unit (for tests)
- shellcheck (for linting)
