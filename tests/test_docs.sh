#!/usr/bin/env bash
# Install instructions must appear verbatim in every place users read them.

ADD='/plugin marketplace add VikramMenon09/crewchief'
INSTALL='/plugin install crewchief@crewchief'

test_install_lines_in_readme_site_and_launch_copy() {
  local f
  for f in README.md docs/index.html launch/product-hunt.md; do
    assert_file "$ROOT/$f" "$f"
    assert_contains "$(cat "$ROOT/$f")" "$ADD" "$f: marketplace add line"
    assert_contains "$(cat "$ROOT/$f")" "$INSTALL" "$f: install line"
  done
}

test_each_plugin_readme_has_its_own_install_line() {
  local p f
  for p in $PLUGINS; do
    f=$ROOT/plugins/$p/README.md
    assert_file "$f" "$p README"
    assert_contains "$(cat "$f")" "/plugin install $p@crewchief" "plugins/$p/README.md"
  done
}

test_each_plugin_readme_is_substantial() {
  local p f words
  for p in $PLUGINS; do
    f=$ROOT/plugins/$p/README.md
    assert_file "$f" "$p README"
    words=$(wc -w <"$f" | tr -d ' ')
    [ "$words" -ge 40 ] || fail "plugins/$p/README.md has only $words words (need at least 40)"
  done
}

test_readme_documents_migration_and_explore_override() {
  local t
  assert_file "$ROOT/README.md"
  t=$(cat "$ROOT/README.md")
  assert_contains "$t" 'uninstall-legacy.sh'
  assert_contains "$t" 'model: haiku'
}

test_contributing_documents_the_dev_loop() {
  local t
  assert_file "$ROOT/CONTRIBUTING.md"
  t=$(cat "$ROOT/CONTRIBUTING.md")
  assert_contains "$t" 'claude --plugin-dir plugins/crewchief'
  assert_contains "$t" 'bash tests/run.sh'
  assert_contains "$t" '/reload-plugins'
}

test_docs_site_is_static_and_ready_for_pages() {
  assert_file "$ROOT/docs/index.html"
  assert_file "$ROOT/docs/.nojekyll"
  assert_not_contains "$(cat "$ROOT/docs/index.html")" '<script src="http' "no third-party scripts"
}

test_link_preview_alt_text_matches_the_image() {
  # The alt text went stale once when the image was redrawn; tie it to the image's source.
  local headline
  headline=$(sed -n 's/.*<h1[^>]*>\(.*\)<\/h1>.*/\1/p' "$ROOT/launch/assets/src/og.html")
  [ -n "$headline" ] || fail "no <h1> found in launch/assets/src/og.html"
  assert_contains "$(grep 'og:image:alt' "$ROOT/docs/index.html")" "$headline" "og:image:alt"
}

test_site_and_launch_sources_have_no_inline_styles() {
  local f
  for f in "$ROOT"/docs/index.html "$ROOT"/launch/assets/src/*.html; do
    assert_not_contains "$(cat "$f")" ' style="' "$(basename "$f"): inline style"
  done
}

test_tier_colour_only_where_a_tier_is_named() {
  # Tier dots are the only colour and mean a model tier; no decorative use.
  local f
  for f in og.html gallery-3-install-one-command.html gallery-4-PLACEHOLDER-real-screenshot.html; do
    assert_not_contains "$(cat "$ROOT/launch/assets/src/$f")" 'class="dot' "$f: tier dots with no tier named"
  done
}
