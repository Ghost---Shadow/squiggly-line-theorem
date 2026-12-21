#!/usr/bin/env bash
# Build the book as a static site: book/build/site/index.html, one page per chapter, and one
# page per note under notes/ (the notes are early access pages of the book).
#
#   bash book/html/build.sh [version]
#
# Needs pandoc and python3. The version is shown in the footer of every page; it defaults to
# "draft". The last step fails the build when a page links to a file that is not in the site.
set -euo pipefail

cd "$(dirname "$0")/.."          # the book folder
version="${1:-draft}"
today="$(date -u +'%-d %B %Y')"
book_title="The Squiggly Line Theorem: A Guided Tour of the Proofs"
site="build/site"
parts="build/html-parts"

rm -rf "$site" "$parts"
mkdir -p "$site" "$parts"

cp html/style.css "$site/style.css"

# Every Markdown page that becomes a page of the site (the filter reads the list to turn a link to
# a page into a link to its .html file), and the reading order of the book with the early access
# pages in it (the filter reads it to write the Previous and Next line of each page).
python3 tools/list_notes.py web > "$parts/pages.txt"
python3 tools/list_notes.py placement --tsv > "$parts/order.tsv"

: > "$parts/assets.txt"    # the filter adds the images and figures each page uses

printf '<div class="footer">Version %s, %s. In the public domain: <a href="LICENSE_PAGE">CC0 1.0</a>.</div>\n' "$version" "$today" \
  > "$parts/after.template"

build_page() {
  local source="$1" output="$2" page_title folder root="" rest
  page_title="$(grep -m1 '^# ' "$source" | sed 's/^# //')"
  if [ "$source" = "README.md" ]; then
    page_title="$book_title"
  else
    page_title="$page_title | $book_title"
  fi

  # The pages of a folder reach the style sheet and the home page by going up one level per folder.
  folder="$(dirname "$output")"
  rest="$folder"
  while [ "$rest" != "." ]; do
    root="../$root"
    rest="$(dirname "$rest")"
  done

  printf '<div class="topbar"><a href="%sindex.html">%s</a><a class="github" href="https://github.com/Ghost---Shadow/squiggly-line-theorem">GitHub</a></div>\n' "$root" "$book_title" \
    > "$parts/before.html"
  sed "s|LICENSE_PAGE|${root}front-and-back-matter/license/index.html|" "$parts/after.template" > "$parts/after.html"

  mkdir -p "$site/$folder"
  pandoc \
    --from gfm \
    --to html5 \
    --standalone \
    --mathjax \
    --lua-filter html/site.lua \
    --syntax-definition html/lean.xml \
    --css "${root}style.css" \
    --metadata lang=en \
    --metadata pagetitle="$page_title" \
    --metadata source="$source" \
    --metadata pages-file="$parts/pages.txt" \
    --metadata order-file="$parts/order.tsv" \
    --metadata assets-file="$parts/assets.txt" \
    --include-before-body "$parts/before.html" \
    --include-after-body "$parts/after.html" \
    --output "$site/$output" \
    "$source"
}

while read -r source; do
  case "$source" in
    README.md) output=index.html ;;
    */README.md) output="${source%README.md}index.html" ;;
    *) output="${source%.md}.html" ;;
  esac
  build_page "$source" "$output"
done < "$parts/pages.txt"

# Copy the images and figures the pages use. The filter listed them as paths in the repository:
# "book/<part>/<page>/x.png" is <part>/<page>/x.png in the site, "book/figures/y.png" is book/figures/y.png.
sort -u "$parts/assets.txt" | while read -r asset; do
  destination="$site/${asset#book/}"
  mkdir -p "$(dirname "$destination")"
  cp "../$asset" "$destination"
done

# The page with sliders for the formulas of the rules of thumb is plain HTML and JavaScript, with
# its copy of three.js: copy the folder as it is. The checklist and the formulas page are Markdown
# with MathJax and are not pages of the site, so the links to them go to the repository.
widget="$site/rules-of-thumb/widget"
mkdir -p "$site/rules-of-thumb"
cp -r rules-of-thumb/widget "$widget"
rm -f "$widget/formulas.test.mjs" "$widget/README.md"
checklist="https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/rules-of-thumb"
sed -i -E "s#href=\"\.\./(the-checklist|formulas)/README\.md\"#href=\"${checklist}/\1/README.md\"#g" \
  "$widget/index.html" "$widget/widget.js"

python3 tools/check_site.py "$site"

echo "built book/$site (version ${version})"
