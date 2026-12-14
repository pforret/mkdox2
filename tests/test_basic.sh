#!/usr/bin/env bash
# test functions should start with test_
# using https://github.com/pgrange/bash_unit
#  fail
#  assert
#  assert "test -e /tmp/the_file"
#  assert_fails "grep this /tmp/the_file" "should not write 'this' in /tmp/the_file"
#  assert_status_code 25 code
#  assert_equals "a string" "another string" "a string should be another string"
#  assert_not_equals "a string" "a string" "a string should be different from another string"
#  fake ps echo hello world

root_folder=$(cd .. && pwd) # tests/.. is root folder
# shellcheck disable=SC2012
# shellcheck disable=SC2035
root_script=$(find "$root_folder" -maxdepth 1 -name "*.sh" | head -1) # normally there should be only 1

test_no_parameters_shows_usage() {
  # script without parameters should give usage info
  assert "$root_script"
}

test_usage_shows_option_verbose() {
  # script without parameters should show option -v or --verbose
  assert_equals 1 "$("$root_script" 2>&1 | grep -c "Usage")"
  assert_equals 1 "$("$root_script" 2>&1 | grep -c "verbose")"
}

# 'new' asks for the template before creating anything or running Docker, so these need no Docker daemon
test_new_menu_lists_three_templates_in_order() {
  local tmp output
  tmp=$(mktemp -d)
  output=$(cd "$tmp" && printf 'x\n' | "$root_script" new demo 2>&1)
  assert_equals "1) simple 2) with_blog 3) karpathy_wiki" "$(echo "$output" | grep -oE '[0-9]\) [a-z_]+' | tr '\n' ' ' | sed 's/ $//')"
  assert_equals 0 "$(echo "$output" | grep -cE 'ai_employee|committee|dev_project')"
  rm -rf "$tmp"
}

test_new_invalid_choice_creates_nothing() {
  local tmp
  tmp=$(mktemp -d)
  assert_status_code 1 "cd '$tmp' && printf '9\\n' | '$root_script' new demo" "invalid choice should exit with status 1"
  assert_equals 1 "$(cd "$tmp" && printf '9\n' | "$root_script" new demo 2>&1 | grep -c 'Invalid choice: 9')"
  assert "test ! -e '$tmp/demo'" "invalid choice should not create the project folder"
  rm -rf "$tmp"
}

test_new_unknown_template_creates_nothing() {
  local tmp
  tmp=$(mktemp -d)
  assert_status_code 1 "cd '$tmp' && '$root_script' -B nope new demo </dev/null" "unknown -B template should exit with status 1"
  assert_equals 1 "$(cd "$tmp" && "$root_script" -B nope new demo </dev/null 2>&1 | grep -c "Template 'nope' not found")"
  assert "test ! -e '$tmp/demo'" "unknown -B template should not create the project folder"
  rm -rf "$tmp"
}

test_build_without_config_fails() {
  local tmp
  tmp=$(mktemp -d)
  mkdir "$tmp/docs" # without docs/, build stops earlier with "No 'docs' folder found"
  assert_status_code 1 "cd '$tmp' && '$root_script' build </dev/null" "build without zensical.toml/mkdocs.yml should exit with status 1"
  assert_equals 1 "$(cd "$tmp" && "$root_script" build </dev/null 2>&1 | grep -c 'No zensical.toml or mkdocs.yml found')"
  rm -rf "$tmp"
}

test_usage_exits_with_status_0() {
  assert_status_code 0 "'$root_script'" "usage screen should exit with status 0"
}


# engine tests: fake 'zensical' and 'docker' commands first in PATH, so neither needs to be installed
make_stubs() {
  # $1 = stub folder; $2 = "with_zensical" to also create a fake zensical
  mkdir -p "$1"
  printf '#!/bin/sh\n[ "$1" = "info" ] && exit 0\necho "DOCKER $*"\n' >"$1/docker"
  chmod +x "$1/docker"
  if [[ "${2:-}" == "with_zensical" ]]; then
    printf '#!/bin/sh\n[ "$1" = "--version" ] && echo 9.9.9 && exit 0\necho "ZENSICAL $*"\n' >"$1/zensical"
    chmod +x "$1/zensical"
  fi
}

# PATH with the stubs and the basics (bash 4+, awk, ...), but without a real zensical
stub_path() {
  echo "$1:$(dirname "$(command -v bash)"):/usr/bin:/bin:/usr/sbin:/sbin"
}

make_project() {
  mkdir -p "$1/docs"
  touch "$1/${2:-zensical.toml}"
}

test_build_auto_uses_local_zensical() {
  local tmp output
  tmp=$(mktemp -d)
  make_stubs "$tmp/bin" with_zensical
  make_project "$tmp/site"
  output=$(cd "$tmp/site" && PATH="$(stub_path "$tmp/bin")" "$root_script" build </dev/null 2>&1)
  assert_equals 1 "$(echo "$output" | grep -c '^ZENSICAL build')"
  assert_equals 0 "$(echo "$output" | grep -c 'DOCKER')"
  rm -rf "$tmp"
}

test_build_auto_without_zensical_uses_docker() {
  local tmp output
  tmp=$(mktemp -d)
  make_stubs "$tmp/bin"
  make_project "$tmp/site"
  output=$(cd "$tmp/site" && PATH="$(stub_path "$tmp/bin")" "$root_script" build </dev/null 2>&1)
  assert_equals 1 "$(echo "$output" | grep -c '^DOCKER run .* build')"
  rm -rf "$tmp"
}

test_build_engine_docker_ignores_local_zensical() {
  local tmp output
  tmp=$(mktemp -d)
  make_stubs "$tmp/bin" with_zensical
  make_project "$tmp/site"
  output=$(cd "$tmp/site" && PATH="$(stub_path "$tmp/bin")" "$root_script" -Z docker build </dev/null 2>&1)
  assert_equals 1 "$(echo "$output" | grep -c '^DOCKER run .* build')"
  assert_equals 0 "$(echo "$output" | grep -c 'ZENSICAL')"
  rm -rf "$tmp"
}

test_build_local_with_mkdocs_yml_passes_config_file() {
  local tmp output
  tmp=$(mktemp -d)
  make_stubs "$tmp/bin" with_zensical
  make_project "$tmp/site" mkdocs.yml
  output=$(cd "$tmp/site" && PATH="$(stub_path "$tmp/bin")" "$root_script" build </dev/null 2>&1)
  assert_equals 1 "$(echo "$output" | grep -c '^ZENSICAL build --config-file mkdocs.yml')"
  rm -rf "$tmp"
}

test_build_engine_local_without_zensical_fails() {
  local tmp output
  tmp=$(mktemp -d)
  make_stubs "$tmp/bin"
  make_project "$tmp/site"
  assert_status_code 1 "cd '$tmp/site' && PATH='$(stub_path "$tmp/bin")' '$root_script' -Z local build </dev/null" "-Z local without zensical should exit with status 1"
  output=$(cd "$tmp/site" && PATH="$(stub_path "$tmp/bin")" "$root_script" -Z local build </dev/null 2>&1)
  assert_equals 1 "$(echo "$output" | grep -c 'install')"
  assert_equals 0 "$(echo "$output" | grep -c 'DOCKER')"
  rm -rf "$tmp"
}

test_build_unknown_engine_fails() {
  local tmp output
  tmp=$(mktemp -d)
  make_stubs "$tmp/bin" with_zensical
  make_project "$tmp/site"
  assert_status_code 1 "cd '$tmp/site' && PATH='$(stub_path "$tmp/bin")' '$root_script' -Z bogus build </dev/null" "unknown engine should exit with status 1"
  output=$(cd "$tmp/site" && PATH="$(stub_path "$tmp/bin")" "$root_script" -Z bogus build </dev/null 2>&1)
  assert_equals 1 "$(echo "$output" | grep -c 'auto|local|docker')"
  rm -rf "$tmp"
}

test_build_engine_from_env_file() {
  local tmp output
  tmp=$(mktemp -d)
  make_stubs "$tmp/bin" with_zensical
  make_project "$tmp/site"
  echo 'ENGINE=docker' >"$tmp/site/.env"
  output=$(cd "$tmp/site" && PATH="$(stub_path "$tmp/bin")" "$root_script" build </dev/null 2>&1)
  assert_equals 1 "$(echo "$output" | grep -c '^DOCKER run .* build')"
  assert_equals 0 "$(echo "$output" | grep -c 'ZENSICAL')"
  rm -rf "$tmp"
}

test_build_local_failure_exits_nonzero() {
  local tmp
  tmp=$(mktemp -d)
  make_stubs "$tmp/bin"
  printf '#!/bin/sh\n[ "$1" = "--version" ] && echo 9.9.9 && exit 0\nexit 3\n' >"$tmp/bin/zensical"
  chmod +x "$tmp/bin/zensical"
  make_project "$tmp/site"
  assert_fails "cd '$tmp/site' && PATH='$(stub_path "$tmp/bin")' '$root_script' build </dev/null" "a failing local zensical build should make mkdox2 fail"
  rm -rf "$tmp"
}

test_install_uses_uv() {
  local tmp output
  tmp=$(mktemp -d)
  make_stubs "$tmp/bin" with_zensical
  # fake uv first in PATH, so the real one (if any) is never called
  printf '#!/bin/sh\necho "UV $*"\n' >"$tmp/bin/uv"
  chmod +x "$tmp/bin/uv"
  output=$(cd "$tmp" && PATH="$(stub_path "$tmp/bin")" "$root_script" install </dev/null 2>&1)
  assert_equals 1 "$(echo "$output" | grep -c '^UV tool install --upgrade zensical')"
  assert_equals 0 "$(echo "$output" | grep -c 'DOCKER')"
  rm -rf "$tmp"
}

# git push guard: fake 'git' that only echoes, in a project with a .git folder
make_git_stub() {
  printf '#!/bin/sh\necho "GIT $*"\n' >"$1/git"
  chmod +x "$1/git"
}

test_build_without_gitpush_does_not_commit_or_push() {
  local tmp output
  tmp=$(mktemp -d)
  make_stubs "$tmp/bin" with_zensical
  make_git_stub "$tmp/bin"
  make_project "$tmp/site"
  mkdir "$tmp/site/.git"
  output=$(cd "$tmp/site" && PATH="$(stub_path "$tmp/bin")" "$root_script" build </dev/null 2>&1)
  assert_equals 1 "$(echo "$output" | grep -c '^ZENSICAL build')"
  assert_equals 0 "$(echo "$output" | grep -cE '^GIT (add|commit|push)')"
  rm -rf "$tmp"
}

test_build_with_gitpush_commits_and_pushes() {
  local tmp output
  tmp=$(mktemp -d)
  make_stubs "$tmp/bin" with_zensical
  make_git_stub "$tmp/bin"
  make_project "$tmp/site"
  mkdir "$tmp/site/.git"
  output=$(cd "$tmp/site" && PATH="$(stub_path "$tmp/bin")" "$root_script" -G build </dev/null 2>&1)
  assert_equals 1 "$(echo "$output" | grep -c '^GIT commit')"
  assert_equals 1 "$(echo "$output" | grep -c '^GIT push')"
  rm -rf "$tmp"
}

test_build_with_gitpush_in_env_file_pushes() {
  local tmp output
  tmp=$(mktemp -d)
  make_stubs "$tmp/bin" with_zensical
  make_git_stub "$tmp/bin"
  make_project "$tmp/site"
  mkdir "$tmp/site/.git"
  echo 'GITPUSH=1' >"$tmp/site/.env"
  output=$(cd "$tmp/site" && PATH="$(stub_path "$tmp/bin")" "$root_script" build </dev/null 2>&1)
  assert_equals 1 "$(echo "$output" | grep -c '^GIT push')"
  rm -rf "$tmp"
}

# print: stub zensical writes the built pages, stub chrome writes the PDF
make_print_stubs() {
  make_stubs "$1"
  cat >"$1/zensical" <<'SH'
#!/usr/bin/env bash
[[ "$1" == "--version" ]] && echo 9.9.9 && exit 0
echo "ZENSICAL $*"
if [[ "$1" == "build" ]]; then
  find docs -name "*.md" | while read -r md; do
    rel="${md#docs/}"
    if [[ "$(basename "$rel")" == "index.md" ]]; then html="site/$(dirname "$rel")/index.html"; else html="site/${rel%.md}/index.html"; fi
    mkdir -p "$(dirname "$html")"
    echo "<html><head><title>${rel%.md} - My \"Site\"</title></head><body dir=ltr data-md-color-primary=teal>$rel</body></html>" >"$html"
  done
fi
SH
  cat >"$1/chrome" <<'SH'
#!/usr/bin/env bash
echo "CHROME $*" >>"$(dirname "$0")/chrome.log"
for arg in "$@"; do
  [[ "$arg" == --print-to-pdf=* ]] && echo "PDF" >"${arg#--print-to-pdf=}"
  [[ "$arg" == file://* ]] && cp "$(echo "${arg#file://}" | sed 's/%20/ /g')" "$(dirname "$0")/last_print.html"
done
exit 0
SH
  chmod +x "$1/zensical" "$1/chrome"
}

make_print_project() {
  make_project "$1"
  mkdir -p "$1/docs/guide"
  echo "# Home" >"$1/docs/index.md"
  echo "# Setup" >"$1/docs/guide/setup.md"
  echo "# Guide" >"$1/docs/guide/index.md"
}

test_print_one_page() {
  local tmp output
  tmp=$(mktemp -d)
  make_print_stubs "$tmp/bin"
  make_print_project "$tmp/site"
  output=$(cd "$tmp/site" && PATH="$(stub_path "$tmp/bin")" "$root_script" -C "$tmp/bin/chrome" print docs/guide/setup.md </dev/null 2>&1)
  assert "test -s '$tmp/site/pdf/guide/setup.pdf'" "print should write pdf/guide/setup.pdf"
  assert_equals 1 "$(grep -c '' "$tmp/bin/chrome.log")"
  assert_equals 1 "$(grep -c 'file://.*/site/guide/setup/_mkdox2_print.html' "$tmp/bin/chrome.log")"
  assert_equals 1 "$(grep -c -- '--headless=new' "$tmp/bin/chrome.log")"
  assert "test ! -e '$tmp/site/site/guide/setup/_mkdox2_print.html'" "print copy should be removed"
  rm -rf "$tmp"
}

test_print_header_footer_from_config() {
  local tmp css
  tmp=$(mktemp -d)
  make_print_stubs "$tmp/bin"
  make_print_project "$tmp/site"
  printf '[project]\nsite_name = "My \\"Site\\""\ncopyright = "&copy; 2026 Me &amp; You &bull; <a href=\\"x\\">link</a>"\n' >"$tmp/site/zensical.toml"
  (cd "$tmp/site" && PATH="$(stub_path "$tmp/bin")" "$root_script" -C "$tmp/bin/chrome" print docs/guide/setup.md </dev/null >/dev/null 2>&1)
  css="$(grep -o '<style>@page.*</style>' "$tmp/bin/last_print.html")"
  assert_equals 1 "$(echo "$css" | grep -c 'size:A4')"
  assert_equals 1 "$(echo "$css" | grep -c '@top-left{content:"My \\"Site\\""')" "header left = site_name, quotes escaped"
  assert_equals 1 "$(echo "$css" | grep -c '@top-right{content:"guide/setup"')" "header right = page title without site name"
  assert_equals 1 "$(echo "$css" | grep -c '@bottom-left{content:"© 2026 Me & You • link"')" "footer = copyright, entities decoded, tags removed"
  assert_equals 1 "$(echo "$css" | grep -c 'counter(pages)')"
  assert_equals 2 "$(echo "$css" | grep -o '@top-[a-z]*{[^}]*font-size:10pt;font-weight:bold}' | grep -c '')" "header is 10pt bold"
  assert_equals 0 "$(echo "$css" | grep -o '@bottom-[a-z]*{[^}]*}' | grep -c 'bold')" "footer stays regular"
  assert_equals 4 "$(echo "$css" | grep -o '@[a-z]*-[a-z]*{[^}]*padding:0 12pt[^}]*}' | grep -c '')" "header/footer indented like the text"
  assert_equals 1 "$(echo "$css" | grep -c 'font-family:var(--md-text-font)')" "header/footer use the theme text font"
  assert_equals 1 "$(echo "$css" | grep -c 'color:var(--md-primary-fg-color')" "header/footer use the theme primary colour"
  assert_equals 1 "$(grep -c '<html data-md-color-primary=teal' "$tmp/bin/last_print.html")" "theme colour copied from <body> to <html>"
  rm -rf "$tmp"
}

test_print_footer_falls_back_to_site_url() {
  local tmp
  tmp=$(mktemp -d)
  make_print_stubs "$tmp/bin"
  make_print_project "$tmp/site"
  rm "$tmp/site/zensical.toml"
  printf 'site_name: Yaml Site\nsite_url: "https://example.test/"\n' >"$tmp/site/mkdocs.yml"
  (cd "$tmp/site" && PATH="$(stub_path "$tmp/bin")" "$root_script" -C "$tmp/bin/chrome" print docs/index.md </dev/null >/dev/null 2>&1)
  assert_equals 1 "$(grep -c '@top-left{content:"Yaml Site"' "$tmp/bin/last_print.html")"
  assert_equals 1 "$(grep -c '@bottom-left{content:"https://example.test/"' "$tmp/bin/last_print.html")"
  rm -rf "$tmp"
}

test_print_folder_and_all() {
  local tmp
  tmp=$(mktemp -d)
  make_print_stubs "$tmp/bin"
  make_print_project "$tmp/site"
  (cd "$tmp/site" && PATH="$(stub_path "$tmp/bin")" "$root_script" -C "$tmp/bin/chrome" print docs/guide </dev/null >/dev/null 2>&1)
  assert_equals "pdf/guide/index.pdf pdf/guide/setup.pdf" "$(cd "$tmp/site" && find pdf -name '*.pdf' | sort | tr '\n' ' ' | sed 's/ $//')"
  rm -rf "$tmp/site/pdf"
  (cd "$tmp/site" && PATH="$(stub_path "$tmp/bin")" "$root_script" -C "$tmp/bin/chrome" print </dev/null >/dev/null 2>&1)
  assert_equals "pdf/guide/index.pdf pdf/guide/setup.pdf pdf/index.pdf" "$(cd "$tmp/site" && find pdf -name '*.pdf' | sort | tr '\n' ' ' | sed 's/ $//')"
  rm -rf "$tmp"
}

test_print_bad_paths_fail() {
  local tmp run
  tmp=$(mktemp -d)
  make_print_stubs "$tmp/bin"
  make_print_project "$tmp/site"
  echo "x" >"$tmp/outside.md"
  run="cd '$tmp/site' && PATH='$(stub_path "$tmp/bin")' '$root_script' -C '$tmp/bin/chrome'"
  assert_status_code 1 "$run print docs/missing.md </dev/null" "missing page should fail"
  assert_status_code 1 "$run print zensical.toml </dev/null" "a non-docs file should fail"
  assert_status_code 1 "$run print ../outside.md </dev/null" "a page outside docs/ should fail"
  assert_equals 1 "$(eval "$run print docs/missing.md </dev/null 2>&1" | grep -c 'Not found')"
  assert_equals 1 "$(eval "$run print ../outside.md </dev/null 2>&1" | grep -c 'Not inside the docs/ folder')"
  touch "$tmp/site/docs/notes.txt"
  assert_equals 1 "$(eval "$run print docs/notes.txt </dev/null 2>&1" | grep -c 'Not a Markdown')"
  rm -rf "$tmp"
}

test_print_without_chrome_fails() {
  local tmp output
  tmp=$(mktemp -d)
  make_print_stubs "$tmp/bin"
  make_print_project "$tmp/site"
  assert_status_code 1 "cd '$tmp/site' && PATH='$(stub_path "$tmp/bin")' '$root_script' -C /nonexistent/chrome print </dev/null" "missing Chrome should fail"
  output=$(cd "$tmp/site" && PATH="$(stub_path "$tmp/bin")" "$root_script" -C /nonexistent/chrome print </dev/null 2>&1)
  assert_equals 1 "$(echo "$output" | grep -c 'Chrome not found')"
  assert_equals 0 "$(echo "$output" | grep -c 'ZENSICAL build')"
  rm -rf "$tmp"
}
