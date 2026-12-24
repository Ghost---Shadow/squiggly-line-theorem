-- Pandoc filter that renders the citations "[@key]", "[@key1; @key2]" and "[@key, section 7.8]".
--
-- The pages are written for GitHub, where the citations are read as typed. In the site and the PDF
-- each key becomes "[Belkin et al. 2019]", linked to its entry on the references page. A paragraph
-- or a list item that is nothing but one citation (the lines of a "## Bibliography") also gets the
-- title. The authors, years and titles come from references.bib at the root of the repository. A
-- citation with a key that is not there is left as typed (tools/check_book.py reports such a key).
--
-- The site build gives the page as metadata "source" (a path from the book folder), and the link
-- then goes to the references page of the site. Without it (the PDF) the link is an anchor.

local BIBLIOGRAPHY = pandoc.path.join({ pandoc.path.directory(PANDOC_SCRIPT_FILE), "..", "..", "references.bib" })
local REFERENCES_PAGE = "front-and-back-matter/references/index.html"

local entries = {}
do
  local file = assert(io.open(BIBLIOGRAPHY, "rb"), "cannot open " .. BIBLIOGRAPHY)
  local text = file:read("a")
  file:close()
  for _, entry in ipairs(pandoc.utils.references(pandoc.read(text, "bibtex"))) do
    entries[entry.id] = entry
  end
end

local link_prefix = "#"

local function read_metadata(meta)
  if meta.source then
    local _, depth = pandoc.utils.stringify(meta.source):gsub("/", "")
    link_prefix = string.rep("../", depth) .. REFERENCES_PAGE .. "#"
  end
end

local function family_name(author)
  return pandoc.utils.stringify(author.family or author.literal or "")
end

local function label_of(entry)
  local authors = entry.author or {}
  local names = authors[1] and family_name(authors[1]) or entry.id
  if #authors == 2 then
    names = names .. " and " .. family_name(authors[2])
  elseif #authors > 2 then
    names = names .. " et al."
  end
  local parts = entry.issued and entry.issued["date-parts"]
  local year = parts and parts[1] and parts[1][1]
  if year then
    names = names .. " " .. pandoc.utils.stringify(tostring(year))
  end
  return names
end

-- The inlines for the inside of one pair of brackets, "@a; @b, section 7.8", or nil when it is not
-- a citation of known entries.
local function render(inside)
  local result = pandoc.Inlines({ pandoc.Str("[") })
  local count = 0
  for part in inside:gmatch("[^;]+") do
    local key, locator = part:match("^%s*@([%w_:%-]+)(.*)$")
    if not key or not entries[key] or not (locator == "" or locator:match("^,")) then
      return nil
    end
    count = count + 1
    if count > 1 then
      result:extend({ pandoc.Str(";"), pandoc.Space() })
    end
    result:insert(pandoc.Link({ pandoc.Str(label_of(entries[key])) }, link_prefix .. key))
    if locator ~= "" then
      result:insert(pandoc.Str(locator))
    end
  end
  result:insert(pandoc.Str("]"))
  return result
end

local function text_of(inline)
  if inline.t == "Str" then
    return inline.text
  end
  if inline.t == "Space" or inline.t == "SoftBreak" then
    return " "
  end
  return nil
end

local function cite_inlines(inlines)
  local result = pandoc.Inlines({})
  local changed = false
  local index = 1
  while index <= #inlines do
    local inline = inlines[index]
    if inline.t == "Str" and inline.text:find("[@", 1, true) then
      -- gather the words up to the closing bracket
      local text, last = inline.text, index
      while not text:match("%[@[^%]]*%]") and inlines[last + 1] and text_of(inlines[last + 1]) do
        last = last + 1
        text = text .. text_of(inlines[last])
      end
      local rest, pieces = text, pandoc.Inlines({})
      local found = false
      while true do
        local before, inside, after = rest:match("^(.-)%[(@[^%]]*)%](.*)$")
        local rendered = inside and render(inside)
        if not rendered then
          break
        end
        if before ~= "" then
          pieces:insert(pandoc.Str(before))
        end
        pieces:extend(rendered)
        rest, found = after, true
      end
      if found then
        if rest ~= "" then
          pieces:insert(pandoc.Str(rest))
        end
        result:extend(pieces)
        changed = true
        index = last + 1
      else
        result:insert(inline)
        index = index + 1
      end
    else
      result:insert(inline)
      index = index + 1
    end
  end
  if changed then
    return result
  end
  return nil
end

-- A block that is one citation and nothing else also gets the title of the work.
local function add_title(block)
  local text = pandoc.utils.stringify(block.content)
  local key = text:match("^%[@([%w_:%-]+)%]$")
  local entry = key and entries[key]
  if not entry or not entry.title then
    return nil
  end
  local content = render("@" .. key)
  content:extend({ pandoc.Space(), pandoc.Emph({ pandoc.Str(pandoc.utils.stringify(entry.title)) }), pandoc.Str(".") })
  block.content = content
  return block
end

return {
  { Meta = read_metadata },
  { Para = add_title, Plain = add_title },
  { Inlines = cite_inlines },
}
