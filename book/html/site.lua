-- Pandoc filter that turns the chapters and the notes, written for reading on GitHub, into pages
-- of a static site. The build script gives it three things as metadata:
--
--   source      the page being built, as a path from the book folder (notes/theorem/x.md)
--   pages-file  a file that lists every Markdown page that becomes a page of the site
--   order-file  the reading order of the book: one line per page, "path<TAB>title<TAB>early access"
--   assets-file a file this filter appends to: the images and figures a page uses, which the
--               build script then copies into the site
--
-- A relative link is resolved against the folder of its own source file, to a path in the
-- repository. Then:
--
--   * A link to a page of the site becomes a link to its .html page, anchor kept.
--   * A link to a folder that has an index page (notes/connections/) becomes a link to that page.
--   * A link to a figure or a graph becomes a link to the copy in the site.
--   * A link to any other file or folder of the repository becomes a link to it on GitHub.
--   * A web link and a link to an anchor on the same page are left alone.
--   * An image, also one written as raw HTML, is copied into the site and its address made relative
--     to the page.

local REPOSITORY = "https://github.com/Ghost---Shadow/squiggly-line-theorem/"

-- Set from the metadata by the first filter at the end of this file, before any link is read.
local source, assets_file
local order = {}   -- the pages of the reading order: { path =, title =, early = }
local pages = {}   -- the pages of the site, by their path in the repository

local function split_anchor(target)
  local path, anchor = target:match("^([^#]*)(#.*)$")
  if path then
    return path, anchor
  end
  return target, ""
end

local function split_path(path)
  local parts = {}
  for part in path:gmatch("[^/]+") do
    parts[#parts + 1] = part
  end
  return parts
end

local function folder_of(path)
  return path:match("^(.*)/[^/]*$") or ""
end

-- The path of a target in the repository ("book/notes/x.md", "graphs/y.png"), or nil when it
-- leaves the repository.
local function resolve(path)
  local parts = split_path(folder_of(source))
  for _, part in ipairs(split_path(path)) do
    if part == ".." then
      if #parts == 0 then
        return nil
      end
      table.remove(parts)
    elseif part ~= "." then
      parts[#parts + 1] = part
    end
  end
  return table.concat(parts, "/")
end

-- A path in the site is a path in the repository without the leading "book/": the site is the book folder.
local function site_path(path)
  return (path:gsub("^book/", ""))
end

local function page_address(path)
  local address = site_path(path)
  if address:match("^README%.md$") or address:match("/README%.md$") then
    return (address:gsub("README%.md$", "index.html"))
  end
  return (address:gsub("%.md$", ".html"))
end

-- The address of `target`, a path in the site, as seen from the folder of the page being built.
local function relative_address(target)
  local from = split_path(folder_of(site_path(source)))
  local to = split_path(target)
  local shared = 0
  while shared < #from and shared < #to - 1 and from[shared + 1] == to[shared + 1] do
    shared = shared + 1
  end
  local up = {}
  for _ = shared + 1, #from do
    up[#up + 1] = ".."
  end
  for index = shared + 1, #to do
    up[#up + 1] = to[index]
  end
  return table.concat(up, "/")
end

local function is_folder(path)
  local listed = pcall(pandoc.system.list_directory, "../" .. path)
  return listed
end

-- Figures and graphs are copied into the site, each at its own path: a figure next to its page is
-- <part>/<page>/x.png, and graphs/x.png stays graphs/x.png.
local function is_asset(path)
  local is_picture = path:match("%.png$") or path:match("%.gif$") or path:match("%.svg$") or path:match("%.jpg$")
  return is_picture and (path:match("^book/") or path:match("^graphs/"))
end

-- The page with sliders for the rules of thumb is plain HTML: build.sh copies its folder as it is.
local function is_copied_folder(path)
  return path:match("^book/rules%-of%-thumb/widget/")
end

local function keep_asset(path)
  local file = io.open(assets_file, "a")
  file:write(path, "\n")
  file:close()
end

local function github_address(path)
  local kind = is_folder(path) and "tree/main/" or "blob/main/"
  return REPOSITORY .. kind .. path
end

local function Link(link)
  local target = link.target
  local is_web_link = target:match("^%a[%w+.-]*:")
  local is_anchor = target:match("^#")
  if is_web_link or is_anchor or target == "" then
    return nil
  end
  local path, anchor = split_anchor(target)
  local resolved = resolve(path)
  if not resolved then
    return nil
  end
  local folder = resolved:gsub("/$", "")
  if pages[resolved] then
    link.target = relative_address(page_address(resolved)) .. anchor
  elseif pages[folder .. "/README.md"] then
    link.target = relative_address(page_address(folder .. "/README.md")) .. anchor
  elseif is_asset(resolved) then
    keep_asset(resolved)
    link.target = relative_address(site_path(resolved)) .. anchor
  elseif is_copied_folder(resolved) then
    link.target = relative_address(site_path(resolved)) .. anchor
  else
    link.target = github_address(folder) .. anchor
  end
  return link
end

local function Image(image)
  local resolved = resolve(image.src)
  if resolved and not image.src:match("^%a[%w+.-]*:") then
    keep_asset(resolved)
    image.src = relative_address(site_path(resolved))
  end
  return image
end

-- An image written as raw HTML (<img src="figures/x.gif">) is treated like a Markdown image.
local function rewrite_raw_html(raw)
  if raw.format ~= "html" then
    return nil
  end
  raw.text = raw.text:gsub('(src=")([^"]+)(")', function(open, address, close)
    local resolved = resolve(address)
    if address:match("^%a[%w+.-]*:") or not resolved then
      return nil
    end
    keep_asset(resolved)
    return open .. relative_address(site_path(resolved)) .. close
  end)
  return raw
end

local EARLY_ACCESS_LINE =
  "Early access: this page is not yet edited to the standard of the chapters."

local function is_navigation_line(block)
  local first = block.t == "Para" and block.content[1]
  return first and first.t == "Str" and (first.text == "Previous:" or first.text == "Next:")
end

local function page_link(page)
  return pandoc.Link({ pandoc.Str(page.title) }, relative_address(page_address("book/" .. page.path)))
end

-- A page of the reading order gets, instead of the hand-written "Previous: ... Next: ..." line of a
-- chapter, one that walks the whole order, the early access pages included. An early access page
-- also gets a line in italics under its title.
local function add_navigation(document)
  local position
  for index, page in ipairs(order) do
    if "book/" .. page.path == source then
      position = index
    end
  end
  if not position then
    return nil
  end
  local blocks = document.blocks
  if #blocks > 0 and is_navigation_line(blocks[#blocks]) then
    blocks:remove(#blocks)
  end
  if order[position].early then
    for index, block in ipairs(blocks) do
      if block.t == "Header" and block.level == 1 then
        blocks:insert(index + 1, pandoc.Para({ pandoc.Emph({ pandoc.Str(EARLY_ACCESS_LINE) }) }))
        break
      end
    end
  end
  local line = pandoc.Inlines({})
  if position > 1 then
    line:extend({ pandoc.Str("Previous:"), pandoc.Space(), page_link(order[position - 1]) })
  end
  if position > 1 and position < #order then
    line:extend({ pandoc.Space(), pandoc.Str("·"), pandoc.Space() })
  end
  if position < #order then
    line:extend({ pandoc.Str("Next:"), pandoc.Space(), page_link(order[position + 1]) })
  end
  blocks:insert(pandoc.Para(line))
  return document
end

-- Three filters, run one after the other: the first reads the metadata, the second needs it, and
-- the third adds the navigation, which must not be turned into links a second time.
local function read_metadata(meta)
  source = "book/" .. pandoc.utils.stringify(meta["source"])
  assets_file = pandoc.utils.stringify(meta["assets-file"])
  for line in io.lines(pandoc.utils.stringify(meta["pages-file"])) do
    if line ~= "" then
      pages["book/" .. line] = true
    end
  end
  for line in io.lines(pandoc.utils.stringify(meta["order-file"])) do
    local path, title, early = line:match("^([^	]*)	(.*)	(%d)$")
    if path then
      order[#order + 1] = { path = path, title = title, early = early == "1" }
    end
  end
end

return {
  { Meta = read_metadata },
  { Link = Link, Image = Image, RawBlock = rewrite_raw_html, RawInline = rewrite_raw_html },
  { Pandoc = add_navigation },
}
