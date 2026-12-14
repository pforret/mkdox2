# Todo — decisions (why things are the way they are; IDs D1, D2, …)

| ID | Status | Title |
|----|--------|-------|
| D1  | superseded | [ai_employee's llmstxt sections leave out docs/templates/ until that folder is renamed](2026-11-01.ai-employee-s-llmstxt-sections-leave.md) |
| D2  | accepted | [All templates enable llmstxt, tags, glightbox, privacy, minify, social and callouts](2026-11-01.all-templates-enable-llmstxt-tags-glightbox.md) |
| D3  | accepted | [CHANGELOG.md gets a version heading for each tagged release; new changes go under a fresh [Unreleased\]](2026-11-01.changelog-md-gets-a-version-heading.md) |
| D4  | accepted | [CHANGELOG.md Unreleased covers every finished todo item, including ones that forgot it](2026-11-01.changelog-md-unreleased-covers-every-finished.md) |
| D5  | accepted | [Command hints and help text in mkdox2.sh say mkdox2, not mkdox](2026-11-01.command-hints-and-help-text-in.md) |
| D6  | accepted | [Dead pip packages leave the Docker image in the next image update, not with the template plugins](2026-11-01.dead-pip-packages-leave-the-docker.md) |
| D7  | accepted | [docs/zensical/compatibility.md follows Zensical's plugin page as the source of truth for plugin status](2026-11-01.docs-zensical-compatibility-md-follows-zensical.md) |
| D8  | accepted | [docs/zensical/compatibility.md states that unsupported third-party plugins are not loaded at all](2026-11-01.docs-zensical-compatibility-md-states-that.md) |
| D9  | accepted | [Drive interactive mkdox2 prompts with expect in manual tests, not piped into script](2026-11-01.drive-interactive-mkdox2-prompts-with-expect.md) |
| D10 | accepted | [Drop the opt-in macOS CI job; CI tests run on ubuntu-latest only](2026-11-01.drop-the-opt-in-macos-ci.md) |
| D11 | accepted | [Enter at the template prompt picks simple](2026-11-01.enter-at-the-template-prompt-picks.md) |
| D12 | accepted | [Hide ai_employee, committee and dev_project from the template menu; keep them usable with -B](2026-11-01.hide-ai-employee-committee-and-dev.md) |
| D13 | accepted | [Leave pre-existing SC2001 shellcheck notes in mkdox2.sh out of the Docker update](2026-11-01.leave-pre-existing-sc2001-shellcheck-notes.md) |
| D14 | accepted | [llmstxt sections follow each template's top-level folders, with llms-full.txt and Copy-as-Markdown](2026-11-01.llmstxt-sections-follow-each-template-s.md) |
| D15 | accepted | [minify runs with minify_html, minify_inline_js and minify_inline_css](2026-11-01.minify-runs-with-minify-html-minify.md) |
| D16 | accepted | [mkdox2 error-path tests check the error message and side effects, not the exit code](2026-11-01.mkdox2-error-path-tests-check-the.md) |
| D17 | accepted | [mkdox2 new chooses and validates the template before Docker or mkdir](2026-11-01.mkdox2-new-chooses-and-validates-the.md) |
| D18 | superseded | [mkdox2 new fills site_url with https://<name>.test/](2026-11-01.mkdox2-new-fills-site-url-with.md) |
| D19 | accepted | [privacy and social plugins are on by default in the templates](2026-11-01.privacy-and-social-plugins-are-on.md) |
| D20 | accepted | [privacy self-hosts only Google Fonts and the glightbox assets (assets_include)](2026-11-01.privacy-self-hosts-only-google-fonts.md) |
| D21 | accepted | [Remove helpers in mkdox2.sh that lose their last caller (find_md_raw_title)](2026-11-01.remove-helpers-in-mkdox2-sh-that.md) |
| D22 | accepted | [Remove the awesome-pages plugin entry from all templates](2026-11-01.remove-the-awesome-pages-plugin-entry.md) |
| D23 | accepted | [Remove the mkdox2 blog action; Zensical's blog plugin generates the index, archive and categories](2026-11-01.remove-the-mkdox2-blog-action-zensical.md) |
| D24 | accepted | [shellcheck.yml installs shellcheck when it is missing, so the workflow also runs under act](2026-11-01.shellcheck-yml-installs-shellcheck-when-it.md) |
| D25 | accepted | [Show a -B usage example for hidden templates in mkdox2 help](2026-11-01.show-a-b-usage-example-for.md) |
| D26 | accepted | [{SITE_URL} is the bare host name; templates write site_url = 'https://{SITE_URL}/'](2026-11-01.site-url-is-the-bare-host.md) |
| D27 | accepted | [Tag pforret/mkdox-zensical with :latest + the Zensical version](2026-11-01.tag-pforret-mkdox-zensical-with-latest.md) |
| D28 | accepted | [Template menu order is a hardcoded array in mkdox2.sh](2026-11-01.template-menu-order-is-a-hardcoded.md) |
| D29 | accepted | [Templates and generated files name the tool pforret/mkdox2, never the old pforret/mkdox](2026-11-01.templates-and-generated-files-name-the.md) |
| D30 | accepted | [Templates ship small example content for their plugins](2026-11-01.templates-ship-small-example-content-for.md) |
| D31 | accepted | [Templates use pymdownx.snippets for includes, not markdown-include or include-markdown](2026-11-01.templates-use-pymdownx-snippets-for-includes.md) |
| D32 | accepted | [The error trap keeps the original exit status; IO:die called directly exits with 1](2026-11-01.the-error-trap-keeps-the-original.md) |
| D33 | accepted | [Use a dedicated docker-container buildx builder (mkdox-builder) for the multi-arch push](2026-11-01.use-a-dedicated-docker-container-buildx.md) |
| D34 | accepted | [with_blog template shows authors and a draft post, not the full blog plugin feature set](2026-11-01.with-blog-template-shows-authors-and.md) |
| D35 | accepted | [Local Zensical is installed with uv tool (pipx fallback), latest version, without the image's pip plugins](2026-12-14.local-zensical-is-installed-with-uv.md) |
| D36 | accepted | [mkdox2 print renders PDFs from the built HTML with local headless Chrome/Chromium](2026-12-14.mkdox2-print-renders-pdfs-from-the.md) |
| D37 | accepted | [serve, build and new use a local zensical when it is on the PATH, Docker otherwise](2026-12-14.serve-build-and-new-use-a.md) |
