#!/bin/sh
# Verifies the Godot 4 agent skills: SKILL.md frontmatter, relative Markdown
# links, and example fixture integrity. POSIX sh only; no Godot binary needed.
set -eu

cd "$(dirname "$0")/.." || exit 1
fails=0
checks=0

ok()  { checks=$((checks + 1)); echo "OK    $1"; }
bad() { checks=$((checks + 1)); fails=$((fails + 1)); echo "FAIL  $1"; }

SKILLS="godot-gdscript-debugging godot-scene-architecture godot-mobile-performance"

echo "== SKILL.md frontmatter =="
for s in $SKILLS; do
  f="skills/$s/SKILL.md"
  if [ ! -f "$f" ]; then bad "$f missing"; continue; fi
  first=$(sed -n '1p' "$f")
  if [ "$first" != "---" ]; then bad "$f: first line is not '---'"; continue; fi
  close=$(awk 'NR>1 && $0=="---" { print NR; exit }' "$f")
  if [ -z "$close" ]; then bad "$f: frontmatter not closed with '---'"; continue; fi
  fm=$(sed -n "2,$((close - 1))p" "$f")
  name=$(printf '%s\n' "$fm" | sed -n 's/^name:[[:space:]]*//p' | head -n 1 | sed 's/^"//; s/"$//')
  desc=$(printf '%s\n' "$fm" | sed -n 's/^description:[[:space:]]*//p' | head -n 1 | sed 's/^"//; s/"$//; s/[[:space:]]*$//')
  if [ "$name" = "$s" ]; then ok "$f: name matches directory"; else bad "$f: name '$name' != '$s'"; fi
  if [ -n "$desc" ]; then ok "$f: description present"; else bad "$f: description missing or empty"; fi
done

echo "== Relative Markdown links =="
tmp=$(mktemp -d "${TMPDIR:-/tmp}/godot-skills.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

: > "$tmp/md"
for s in $SKILLS; do
  find "skills/$s" -type f -name '*.md' >> "$tmp/md"
done
if [ -d examples ]; then find examples -type f -name '*.md' >> "$tmp/md"; fi

: > "$tmp/links"
while IFS= read -r md; do
  dir=$(dirname "$md")
  grep -o ']([^)]*)' "$md" 2>/dev/null | sed 's/^](//; s/)$//' | while IFS= read -r target; do
    target=$(printf '%s' "$target" | sed 's/[[:space:]].*$//')
    case "$target" in
      ""|http://*|https://*|mailto:*|"#"*) continue ;;
    esac
    path=$(printf '%s' "$target" | sed 's/#.*$//')
    [ -z "$path" ] && continue
    case "$path" in
      /*) full="$path" ;;
      *) full="$dir/$path" ;;
    esac
    if [ -e "$full" ]; then echo "ok|$md|$target"; else echo "bad|$md|$target"; fi
  done
done < "$tmp/md" > "$tmp/links"

link_total=0
broken=0
while IFS='|' read -r status md target; do
  [ -z "$status" ] && continue
  link_total=$((link_total + 1))
  checks=$((checks + 1))
  if [ "$status" = "bad" ]; then
    broken=$((broken + 1))
    fails=$((fails + 1))
    echo "FAIL  broken link: $md -> $target"
  fi
done < "$tmp/links"
if [ "$link_total" -eq 0 ]; then
  bad "no relative links found"
elif [ "$broken" -eq 0 ]; then
  echo "OK    $link_total relative link(s) resolve"
else
  echo "INFO  $broken of $link_total relative link(s) broken"
fi

echo "== Example fixtures =="
gd_count=0
for g in $(find examples -type f -name '*.gd' | sort); do
  gd_count=$((gd_count + 1))
  if [ ! -s "$g" ]; then bad "$g is empty"; continue; fi
  if grep -q -e '^extends ' -e '^class_name ' "$g"; then
    ok "$g: non-empty, has extends/class_name"
  else
    bad "$g: missing 'extends' or 'class_name'"
  fi
  case "$g" in
    */after/*)
      legacy=$(sed 's/@onready var//g; s/@export var//g' "$g" | grep -c -e 'onready var' -e 'export var' -e 'yield(' || true)
      if [ "$legacy" -gt 0 ]; then bad "$g: Godot 3 legacy syntax"; else ok "$g: no Godot 3 legacy syntax"; fi
      ;;
  esac
done
[ "$gd_count" -gt 0 ] || bad "no .gd examples found"

tscn_count=0
for t in $(find examples -type f -name '*.tscn' | sort); do
  tscn_count=$((tscn_count + 1))
  head1=$(sed -n '1p' "$t")
  case "$head1" in
    "[gd_scene"*)
      if printf '%s' "$head1" | grep -q 'format=3'; then ok "$t: gd_scene format=3"; else bad "$t: missing format=3"; fi
      ;;
    *) bad "$t: does not start with [gd_scene" ;;
  esac
done
[ "$tscn_count" -gt 0 ] || bad "no .tscn examples found"

for s in $SKILLS; do
  for d in before after; do
    if [ -d "examples/$s/$d" ]; then ok "examples/$s/$d exists"; else bad "examples/$s/$d missing"; fi
  done
done

echo "== Godot engine check (optional) =="
GODOT_BIN=""
if command -v godot >/dev/null 2>&1; then GODOT_BIN=godot
elif command -v godot4 >/dev/null 2>&1; then GODOT_BIN=godot4
fi
if [ -z "$GODOT_BIN" ]; then
  echo "SKIP  Godot binary not found in PATH; headless engine checks skipped."
else
  echo "INFO  Found $GODOT_BIN: $("$GODOT_BIN" --version 2>/dev/null | head -n 1)"
  echo "SKIP  Examples are standalone snippets without a project.godot; no headless run performed."
fi

echo "== Summary =="
if [ "$fails" -eq 0 ]; then
  echo "All $checks checks passed."
  exit 0
fi
echo "$fails of $checks checks failed."
exit 1
