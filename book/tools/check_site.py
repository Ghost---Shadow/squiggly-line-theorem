"""Check a built copy of the site: every local link and image points at a file that exists.

    python3 book/tools/check_site.py book/build/site

Every `href` and `src` of every page that is not a web link must name a file of the site; a
link to a page may carry an #anchor, which should name an id on that page. A dead file is an
error (exit 1). A missing anchor is only reported, because a note may carry an old anchor.
Only the standard library is needed.
"""
import html.parser
import pathlib
import sys
import urllib.parse


class Collector(html.parser.HTMLParser):
    def __init__(self):
        super().__init__()
        self.addresses = []   # (attribute, value)
        self.ids = set()

    def handle_starttag(self, tag, attributes):
        for name, value in attributes:
            if name in ("href", "src") and value:
                self.addresses.append((name, value))
            elif name in ("id", "name") and value:
                self.ids.add(value)


def is_local(address):
    parsed = urllib.parse.urlparse(address)
    return not parsed.scheme and not parsed.netloc


def main(site):
    site = pathlib.Path(site).resolve()
    pages = sorted(site.rglob("*.html"))
    collected = {}
    for page in pages:
        collector = Collector()
        collector.feed(page.read_text(encoding="utf-8"))
        collected[page] = collector

    checked = 0
    dead = []
    missing_anchors = []
    for page, collector in collected.items():
        for name, address in collector.addresses:
            if not is_local(address):
                continue
            parsed = urllib.parse.urlparse(address)
            path = urllib.parse.unquote(parsed.path)
            target = page if path == "" else (page.parent / path).resolve()
            checked += 1
            # A file outside the site is dead even when the machine that builds happens to have it
            # (pandoc's --mathjax pointed at /usr/share/javascript/mathjax/MathJax.js, 24 Dec 2026).
            if not target.is_file() or site not in target.parents:
                dead.append(f"{page.relative_to(site)}: {name}={address}")
            elif parsed.fragment and target in collected:
                if urllib.parse.unquote(parsed.fragment) not in collected[target].ids:
                    missing_anchors.append(f"{page.relative_to(site)}: {address}")

    for line in dead:
        print("dead:", line)
    for line in missing_anchors[:20]:
        print("no such anchor:", line)
    if len(missing_anchors) > 20:
        print(f"... and {len(missing_anchors) - 20} more missing anchors")
    print(f"checked {checked} local links and images in {len(pages)} pages: "
          f"{len(dead)} dead, {len(missing_anchors)} missing anchors")
    return 1 if dead else 0


if __name__ == "__main__":
    if len(sys.argv) != 2:
        print(__doc__)
        sys.exit(2)
    sys.exit(main(sys.argv[1]))
