![bash_unit CI](https://github.com/pforret/mkdox2/workflows/bash_unit%20CI/badge.svg)
![Shellcheck CI](https://github.com/pforret/mkdox2/workflows/Shellcheck%20CI/badge.svg)
![GH Language](https://img.shields.io/github/languages/top/pforret/mkdox2)
![GH stars](https://img.shields.io/github/stars/pforret/mkdox2)
![GH tag](https://img.shields.io/github/v/tag/pforret/mkdox2)
![GH License](https://img.shields.io/github/license/pforret/mkdox2)
[![basher install](https://img.shields.io/badge/basher-install-white?logo=gnu-bash&style=flat)](https://www.basher.it/package/)

# pforret/mkdox2

![](assets/mkdox2.jpg)

Convenient bash wrapper for Zensical/Mkdocs Material projects, via a local Zensical install or Docker

## 🔥 Usage

```
Program : mkdox2  by peter@forret.com
Version : v2.2.3 (Dec 14 09:37:43 2026)
Purpose : easy wrapper for Zensical/Material (local install or Docker)
Usage   : mkdox2 [-h] [-q] [-v] [-f] [-B <TEMPLATE>] [-G] [-I] [-Q] [-R] [-T] [-l <log_dir>] [-t <tmp_dir>] [-D <DOCKER>] [-C <CHROME>] [-Z <ENGINE>] [-E <TITLE>] [-H <HISTORY>] [-L <LENGTH>] [-P <PORT>] [-S <SECS>] <action> <input?> <output?>
Flags, options and parameters:
    -h|--help        : [flag] show usage [default: off]
    -q|--quiet       : [flag] no output [default: off]
    -v|--verbose     : [flag] also show debug messages [default: off]
    -f|--force       : [flag] do not ask for confirmation (always yes) [default: off]
    -B|--TEMPLATE <?>: [option] template to use for mkdox2 new
    -G|--GITPUSH     : [flag] push to git after commit [default: off]
    -I|--INDEX       : [flag] build index.md if index.pre/.post present (for mkdox2 build) [default: off]
    -Q|--SHORT       : [flag] include short contents of page (for mkdox2 toc) [default: off]
    -R|--RECURSIVE   : [flag] also list subfolders (for mkdox2 toc) [default: off]
    -T|--TREE        : [flag] list as tree (for mkdox2 toc) [default: off]
    -l|--log_dir <?> : [option] folder for log files   [default: ~/log/mkdox2]
    -t|--tmp_dir <?> : [option] folder for temp files  [default: /tmp/mkdox2]
    -D|--DOCKER <?>  : [option] docker image to use  [default: pforret/mkdox-zensical]
    -C|--CHROME <?>  : [option] path to Chrome/Chromium for mkdox2 print (default: autodetect)
    -Z|--ENGINE <?>  : [option] run Zensical with: auto (local if installed, else docker), local, docker  [default: auto]
    -E|--TITLE <?>   : [option] set site title
    -H|--HISTORY <?> : [option] days to take into account for mkdox2 recent  [default: 7]
    -L|--LENGTH <?>  : [option] max commit message length  [default: 99]
    -P|--PORT <?>    : [option] http port for serve
    -S|--SECS <?>    : [option] seconds to wait for launching a browser  [default: 5]
    <action>         : [choice] action to perform  [options: new,serve,post,images,build,print,recent,toc,install,check,env,update]
    <input>          : [parameter] input folder name (optional)
    <output>         : [parameter] output file name (optional)
                                  @github.com:pforret/mkdox2.git                                             
### TIPS & EXAMPLES
* use mkdox2 new to create new Zensical project
  mkdox2 new <name>
  mkdox2 -B dev_project new <name>
* use mkdox2 build to create static HTML site in _site folder
  mkdox2 build
* use mkdox2 print <path> to save pages as A4 PDFs in pdf/ (a .md file, a folder, or all of docs/)
  mkdox2 print docs/index.md
  mkdox2 print docs/about
* use mkdox2 serve to start local website server (for preview)
  mkdox2 serve
* use mkdox2 images to list all images in a folder into a .md file
  mkdox2 images docs/some/folder docs/some/folder/images.md
* use mkdox2 toc <folder> <file> to create Table Of Contents for all Markdown files in folder
  mkdox2 toc faq/services
  mkdox2 -R toc . index
* use mkdox2 recent to quickly list all pages changed in last N days
  mkdox2 recent >> changes.md
  mkdox2 -H 2 recent | sed 's|* |\&bull; |' >> changes.md
* use mkdox2 install to install (or upgrade) Zensical locally, so serve/build/new don't need Docker
  mkdox2 install
* use mkdox2 check to check if this script is ready to execute and what values the options/flags are
  mkdox2 check
* use mkdox2 env to generate an example .env file
  mkdox2 env > .env
* use mkdox2 update to update to the latest version
  mkdox2 update
* >>> bash script created with pforret/bashew
* >>> for bash development, also check out pforret/setver and pforret/progressbar
```

## ⚡️ Examples

```bash
# create new Mkdocs Material project in folder 'Intranet'
> mkdox2 new Intranet

# serve Mkdocs project on http://localhost:8800
> mkdox2 -P 8800 serve

# build all HTML pages in /site
> mkdox2 build

# create table of contents
> mkdox2 toc
* [Changelog](CHANGELOG.md)
* [Contributor Covenant Code Of Conduct](CODE_OF_CONDUCT.md)
* [Contributing](CONTRIBUTING.md)
* [Pforret Mkdox](README.md)

# list all subpages in tree structure
> mkdox2 -R -T toc
* [ ] [Changelog](CHANGELOG.md)
* [ ] [Contributor Covenant Code Of Conduct](CODE_OF_CONDUCT.md)
* [ ] [Contributing](CONTRIBUTING.md)
* [ ] [Pforret Mkdox](README.md)
* [ ] [&rarr; &rarr; Markdown Extensions](temp/docs/extensions.md)
* [ ] [&rarr; &rarr; Welcome To Mkdocs](temp/docs/index.md)
* [ ] [&rarr; &rarr; Installed Plugins](temp/docs/plugins.md)
* [ ] [&rarr; &rarr; Markdown Extensions](templates/docs/extensions.md)
* [ ] [&rarr; &rarr; {site Name}](templates/docs/index.md)
* [ ] [&rarr; &rarr; Installed Plugins](templates/docs/plugins.md)

# list all recently changed pages
> mkdox2 -H 3 -R recent
* [Pforret Mkdox](README.md)


```

## 🏎️ Local Zensical (no Docker)

`mkdox2 serve`, `build` and `new` run Zensical in Docker by default, but when `zensical` is installed
locally they use that instead: no container start and native file watching, so it is much faster.

	$ mkdox2 install            # installs/upgrades Zensical with uv (or pipx)
	$ mkdox2 serve              # now runs the local zensical

Choose the engine with `-Z|--ENGINE` (or `ENGINE=...` in `.env`):

* `auto` (default): local `zensical` if it is on the PATH, else Docker
* `local`: always local (fails with a hint to run `mkdox2 install` when missing)
* `docker`: always the `pforret/mkdox-zensical` image (needs Docker running)

## 🖨️ PDF export

`mkdox2 print` builds the site and saves pages as A4 PDFs in `pdf/`, mirroring `docs/`:

	$ mkdox2 print docs/guide/setup.md   # → pdf/guide/setup.pdf
	$ mkdox2 print docs/guide            # one PDF per page in that folder (recursive)
	$ mkdox2 print                       # every page in docs/

The PDFs are printed from the built site with headless Google Chrome or Chromium (autodetected, or
`-C /path/to/chrome`), so they look like the website: Mermaid diagrams, emoji, admonitions and tabs
included, without the site navigation. Each PDF page gets a header with the `site_name` and the page
title, and a footer with the `copyright` (or the `site_url` when there is none) and the page number, in the theme's text font and primary colour (header in bold),
taken from `zensical.toml` or `mkdocs.yml`. Mermaid is loaded from the internet, so diagrams need
a network connection. Add `pdf/` to `.gitignore` if you don't want the PDFs in git.

## 🚀 Installation

with [basher](https://github.com/basherpm/basher)

	$ basher install pforret/mkdox2

or with `git`

	$ git clone https://github.com/pforret/mkdox2.git
	$ cd mkdox2

## Stargazers over time 

[![Stargazers over time](https://starchart.cc/pforret/mkdox2.svg?variant=adaptive)](https://starchart.cc/pforret/mkdox2)


## 📝 Acknowledgements

* script created with [bashew](https://github.com/pforret/bashew)

[![Built with Material for MkDocs](https://img.shields.io/badge/Material_for_MkDocs-526CFE?style=for-the-badge&logo=MaterialForMkDocs&logoColor=white)](https://squidfunk.github.io/mkdocs-material/)

&copy; 2024 Peter Forret - [blog.forret.com](https://blog.forret.com)
