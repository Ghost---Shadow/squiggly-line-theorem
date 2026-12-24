# Release notes: v0.10.1 (25 Dec 2026)

A fix for the web site of [v0.10.0](release-notes-v0.10.0.md), whose notes say what is in this version.
The Lean library and the PDF are the same.

- **The site of v0.10.0 was not deployed.** Its build failed in CI, on the tag only, since the site is
  built for deployment only on a tag. The formulas of four pages were to be drawn by MathJax, and the
  pandoc of CI wrote the address of a file on the build machine for it, and a second script from
  `polyfill.io`, a domain that is no longer trusted. The link check stopped the build, so nothing of it
  went on line.
- **Formulas on the site are now MathML** (`--mathml` in `book/html/build.sh`), which a browser draws by
  itself. No page of the site loads a script from another site. Two formulas used `\Bigl[` and `\Bigr]`,
  which the conversion does not know; they now use `\Big[` and `\Big]`.
- **The link check** (`book/tools/check_site.py`) counts a file outside the site as dead even when the
  machine that builds has it, which is how the first build passed on the author's machine.

The clean build of this version, made from `git archive` of the commit, has 173 web pages and a PDF of
2569 pages.
