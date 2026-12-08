#!/usr/bin/env bash
# Plugin icons and site images: real PNGs of the required size.

# png_size FILE: print "WIDTH HEIGHT" read from the PNG header, or "0 0" when FILE is missing
# or is not a PNG.
png_size() {
  local magic w h
  if [ ! -f "$1" ]; then
    echo "0 0"
    return 0
  fi
  magic=$(od -An -tx1 -N8 "$1" | tr -d ' \n')
  if [ "$magic" != "89504e470d0a1a0a" ]; then
    echo "0 0"
    return 0
  fi
  w=$(od -An -tu1 -j16 -N4 "$1" | awk '{for (i = 1; i <= NF; i++) v = v * 256 + $i} END {print v + 0}')
  h=$(od -An -tu1 -j20 -N4 "$1" | awk '{for (i = 1; i <= NF; i++) v = v * 256 + $i} END {print v + 0}')
  echo "$w $h"
}

test_plugin_icons_are_square_pngs_in_range() {
  local p f size w h bytes
  for p in $PLUGINS; do
    f=$ROOT/plugins/$p/.claude-plugin/icon.png
    assert_file "$f" "$p icon"
    size=$(png_size "$f")
    w=${size% *}
    h=${size#* }
    [ "$w" -gt 0 ] || fail "$p icon is not a PNG"
    assert_eq "$w" "$h" "$p icon must be square"
    [ "$w" -ge 512 ] && [ "$w" -le 2048 ] || fail "$p icon is ${w}px; must be 512-2048"
    bytes=$(wc -c <"$f" | tr -d ' ')
    assert_lt "$bytes" 2000000 "$p icon file size"
  done
}

test_og_image_is_1200_by_630() {
  assert_file "$ROOT/docs/assets/og.png"
  assert_eq "1200 630" "$(png_size "$ROOT/docs/assets/og.png")" "docs/assets/og.png size"
}

test_site_icon_is_a_square_png() {
  local size
  assert_file "$ROOT/docs/assets/icon.png"
  size=$(png_size "$ROOT/docs/assets/icon.png")
  [ "${size% *}" -gt 0 ] || fail "docs/assets/icon.png is not a PNG"
  assert_eq "${size% *}" "${size#* }" "docs/assets/icon.png must be square"
}

test_launch_assets_include_thumbnail_and_three_gallery_frames() {
  # File names are not fixed by the spec, so classify launch/assets/*.png by size.
  local f size thumbs=0 frames=0
  assert_dir "$ROOT/launch/assets"
  for f in "$ROOT"/launch/assets/*.png; do
    [ -e "$f" ] || continue
    size=$(png_size "$f")
    [ "$size" = "240 240" ] && thumbs=$((thumbs + 1))
    [ "$size" = "1270 760" ] && frames=$((frames + 1))
  done
  [ "$thumbs" -ge 1 ] || fail "no 240x240 PNG thumbnail in launch/assets"
  [ "$frames" -ge 3 ] || fail "found $frames PNGs of 1270x760 in launch/assets; need at least 3"
}
