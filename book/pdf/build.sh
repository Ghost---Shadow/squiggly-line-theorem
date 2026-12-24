#!/usr/bin/env bash
# Build the book as one PDF: book/build/the-squiggly-line-theorem-book.pdf
#
#   bash book/pdf/build.sh [version]
#
# Needs pandoc, python3, XeLaTeX and the DejaVu fonts. Each note of book/notes/ follows its
# chapter; tools/list_notes.py says which and in what order. The version is printed on the
# title page; it defaults to "draft".
set -euo pipefail

cd "$(dirname "$0")/.."          # the book folder: image paths start here
version="${1:-draft}"
today="$(date -u +'%-d %B %Y')"

mkdir -p build
rm -rf build/pdf-parts

# The files in reading order, each note after the chapter it follows. Before each note the tool
# writes a marker file in build/pdf-parts, which the filter turns into the line "Early access: ..."
# under the note's title.
# Assigned on its own line, so that a failure of the tool stops the build.
files="$(python3 tools/list_notes.py pdf build/pdf-parts)"

# rebase_relative_paths: a link or an image in a note is written relative to the note's own
# folder; pandoc rewrites it relative to this folder, which is where the build runs.
pandoc \
  --from gfm+smart+rebase_relative_paths \
  --metadata-file pdf/metadata.yaml \
  --metadata date="Version ${version}, ${today}. In the public domain: CC0 1.0 (see the License page)." \
  --lua-filter tools/citations.lua \
  --lua-filter pdf/book.lua \
  --pdf-engine xelatex \
  --top-level-division chapter \
  --number-sections \
  --toc --toc-depth 1 \
  --output build/the-squiggly-line-theorem-book.pdf \
  $files

echo "built book/build/the-squiggly-line-theorem-book.pdf (version ${version})"
