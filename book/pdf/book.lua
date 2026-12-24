-- Pandoc filter that turns the chapters, written for reading on GitHub, into
-- one book.
--
--   * A chapter title "3. Slope" loses its number: LaTeX numbers chapters.
--     A title with no number (Preface, Glossary) becomes an unnumbered chapter.
--   * The first chapter of each part gets a part page before it.
--   * The "Previous: ... Next: ..." line at the end of a chapter is dropped.
--   * A link to a file in the repository becomes a link to that file on GitHub.
--   * A code block is set in small type, with long lines wrapped.
--   * A table gets column widths, so that it fits the page. One that does not fit even at the
--     smallest size is set on a page turned sideways.
--   * Sections of an unnumbered chapter are unnumbered too.

local REPOSITORY =
  "https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/"

-- A name in code type cannot break across lines, so a long snake_case name or a path runs off the
-- page. The filter puts a zero-width space after an underscore, a slash and a dot between names;
-- metadata.yaml turns it into a place where LaTeX may break the line (and prints nothing).
local BREAK_OPPORTUNITY = "\u{200B}"

local function count_letters(text)
  return utf8.len(text) or #text
end

local PART_BEFORE_CHAPTER = {
  ["1."] = "The theorem",
  ["8."] = "Networks",
  ["13."] = "The same tools elsewhere: a map",
  ["17."] = "Training, proof by proof",
  ["28."] = "Architecture, proof by proof",
  ["36."] = "Averages, proof by proof",
  ["42."] = "New inputs, proof by proof",
  ["47."] = "Where the proofs stop",
  ["48."] = "Connections",
}

local function to_repository_url(target)
  local is_web_link = target:match("^%a[%w+.-]*:")
  local is_anchor = target:match("^#")
  if is_web_link or is_anchor then
    return nil
  end
  local path = "book/" .. target
  local replaced = 1
  while replaced > 0 do
    path, replaced = path:gsub("[^/]+/%.%./", "", 1)  -- "book/../lean" is "lean"
  end
  return REPOSITORY .. path
end

function Link(link)
  local url = to_repository_url(link.target)
  if url then
    link.target = url
  end
  return link
end

local in_unnumbered_chapter = false

-- The build script puts a marker before each early access page (see tools/list_notes.py): the
-- HTML comment "early-access-page". The page's title is the next level 1 heading, and gets a line
-- in italics under it.
local EARLY_ACCESS_LINE =
  "Early access: this page is not yet edited to the standard of the chapters."
local pending_early_access = false

function RawBlock(block)
  if block.format == "html" and block.text:match("^<!%-%-early%-access%-page%-%->") then
    pending_early_access = true
    return {}
  end
  return nil
end

function Header(header)
  if header.level ~= 1 then
    if in_unnumbered_chapter then
      header.classes:insert("unnumbered")  -- no "0.1" inside the preface
    end
    return header
  end
  local first = header.content[1]
  local chapter_number = first and first.t == "Str" and first.text:match("^%d+%.$")
  in_unnumbered_chapter = not chapter_number
  if not chapter_number then
    header.classes:insert("unnumbered")
    if pending_early_access then
      pending_early_access = false
      return { header, pandoc.Para({ pandoc.Emph({ pandoc.Str(EARLY_ACCESS_LINE) }) }) }
    end
    return header
  end
  table.remove(header.content, 1)
  if header.content[1] and header.content[1].t == "Space" then
    table.remove(header.content, 1)
  end
  local part_title = PART_BEFORE_CHAPTER[chapter_number]
  if part_title then
    return { pandoc.RawBlock("latex", "\\part{" .. part_title .. "}"), header }
  end
  return header
end

function Para(paragraph)
  local first = paragraph.content[1]
  local is_navigation = first and first.t == "Str"
    and (first.text == "Previous:" or first.text == "Next:")
  if is_navigation then
    return {}
  end
  return nil
end

-- A table written for GitHub has no column widths, so LaTeX would set every
-- cell on one line and run off the page. Give each column a share of the
-- page in proportion to how much it holds.
local LONGEST_CELL_COUNTED = 45   -- a longer cell wraps instead of widening
local ROOM_PER_LETTER_OF_A_NAME = 1.6  -- a name in code type cannot break

-- Whatever the shares, a column must still hold its longest word, which cannot break. A column
-- gets at least the room that word needs, measured in points of the table type (10 pt DejaVu Serif).
local PAGE_WIDTH_POINTS = 451        -- A4 with a margin of one inch
local TURNED_PAGE_WIDTH_POINTS = 698 -- the same page turned sideways
local PADDING_POINTS_PER_COLUMN = 12 -- LaTeX leaves 6 pt each side of a column
local CAPITAL_POINTS = 8
local LETTER_POINTS = 6.2
local DIGIT_POINTS = 6.4
local SIGN_POINTS = 8.4  -- a plus or a minus sign

-- A table with many columns does not fit at the small type size. The sizes tried, in order: the
-- size command, how much narrower its letters are, and the space LaTeX leaves at each side of a
-- column. The last one is used when none fits.
local TABLE_SIZES = {
  { command = "\\small",        scale = 1.0,  side = 6 },
  { command = "\\footnotesize", scale = 0.9,  side = 3 },
  { command = "\\scriptsize",   scale = 0.8,  side = 2 },
  { command = "\\tiny",         scale = 0.6,  side = 1 },
}

-- The words of a cell, with the places where a word may break counted as spaces. The cell may not
-- have been through Str and Code yet, so the places are found here again (a hyphen breaks too).
local function words(text)
  -- A full stop between two digits is not such a place: a number cannot break.
  return text:gsub(BREAK_OPPORTUNITY, " "):gsub("([/:._-])(%a)", "%1 %2"):gmatch("%S+")
end

local function longest_word(text)
  local longest = 0
  for word in words(text) do
    longest = math.max(longest, count_letters(word))
  end
  return longest
end

local function longest_word_points(text)
  local longest = 0
  for word in words(text) do
    local points = 0
    for _, character in utf8.codes(word) do
      local width = LETTER_POINTS
      if character >= 65 and character <= 90 then
        width = CAPITAL_POINTS
      elseif character >= 48 and character <= 57 then
        width = DIGIT_POINTS
      elseif character == 43 or character == 0x2212 then
        width = SIGN_POINTS
      end
      points = points + width
    end
    longest = math.max(longest, points)
  end
  return longest
end

function Table(table_block)
  local simple = pandoc.utils.to_simple_table(table_block)
  local weights = {}
  local room_needed = {}   -- in points
  local function measure(cells)
    for column, cell in ipairs(cells) do
      local text = pandoc.utils.stringify(pandoc.Div(cell))
      local cell_length = math.min(count_letters(text), LONGEST_CELL_COUNTED)
      local name_length = longest_word(text) * ROOM_PER_LETTER_OF_A_NAME
      weights[column] = math.max(weights[column] or 4, cell_length, name_length)
      room_needed[column] = math.max(room_needed[column] or 0, longest_word_points(text))
    end
  end
  measure(simple.header)
  for _, row in ipairs(simple.rows) do
    measure(row)
  end
  local total = 0
  for _, weight in ipairs(weights) do
    total = total + weight
  end
  local shares = {}
  for column, weight in ipairs(weights) do
    shares[column] = weight / total
  end

  -- Raise a column that is too narrow for its longest word to the room it needs and take that
  -- room from the others in proportion; repeat, as the others may then be too narrow.
  local columns = #shares
  local words_width = 0
  for column = 1, columns do
    words_width = words_width + room_needed[column]
  end
  local function size_that_fits(width)
    for _, candidate in ipairs(TABLE_SIZES) do
      if words_width * candidate.scale + 2 * candidate.side * columns <= width then
        return candidate
      end
    end
  end
  local page_width = PAGE_WIDTH_POINTS
  local size = size_that_fits(page_width)
  local turned = not size
  if turned then
    page_width = TURNED_PAGE_WIDTH_POINTS
    size = size_that_fits(page_width) or TABLE_SIZES[#TABLE_SIZES]
  end
  for column = 1, columns do
    room_needed[column] = room_needed[column] * size.scale
  end
  local usable = page_width - 2 * size.side * columns

  -- If even the smallest size cannot hold the longest word of every column, cap the widest needs at
  -- one level, so that the columns with short words still get all they need.
  local sorted = {}
  local total_needed = 0
  for column = 1, columns do
    sorted[column] = room_needed[column]
    total_needed = total_needed + room_needed[column]
  end
  if total_needed > usable then
    table.sort(sorted)
    local left = usable
    local cap = usable / columns
    for position, need in ipairs(sorted) do
      cap = left / (columns - position + 1)
      if need > cap then
        break
      end
      left = left - need
    end
    for column = 1, columns do
      room_needed[column] = math.min(room_needed[column], cap)
    end
  end
  local fixed = {}
  for _ = 1, columns do
    local changed = false
    for column, share in ipairs(shares) do
      local floor = room_needed[column] / usable
      if not fixed[column] and share < floor then
        fixed[column] = true
        shares[column] = floor
        changed = true
      end
    end
    if not changed then
      break
    end
    local fixed_share, free_share = 0, 0
    for column, share in ipairs(shares) do
      if fixed[column] then
        fixed_share = fixed_share + share
      else
        free_share = free_share + share
      end
    end
    for column, share in ipairs(shares) do
      if not fixed[column] then
        shares[column] = share * math.max(1 - fixed_share, 0.05) / free_share
      end
    end
  end
  local sum = 0
  for _, share in ipairs(shares) do
    sum = sum + share
  end
  for column, share in ipairs(shares) do
    simple.widths[column] = share / sum
  end
  local sized_table = pandoc.utils.from_simple_table(simple)
  local blocks = { sized_table }
  if size ~= TABLE_SIZES[1] then
    blocks = {
      pandoc.RawBlock("latex", "{\\renewcommand{\\tablesize}{" .. size.command .. "}"
        .. "\\setlength{\\tabcolsep}{" .. size.side .. "pt}"),
      sized_table,
      pandoc.RawBlock("latex", "}"),
    }
  end
  if turned then
    table.insert(blocks, 1, pandoc.RawBlock("latex", "\\begin{landscape}"))
    table.insert(blocks, pandoc.RawBlock("latex", "\\end{landscape}"))
  end
  return blocks
end

function CodeBlock(block)
  return pandoc.RawBlock("latex",
    "\\begin{Verbatim}[breaklines,breakanywhere,fontsize=\\footnotesize]\n"
      .. block.text .. "\n\\end{Verbatim}")
end

function Code(code)
  code.text = code.text
    :gsub("([_/])", "%1" .. BREAK_OPPORTUNITY)
    :gsub("%.(%a)", "." .. BREAK_OPPORTUNITY .. "%1")
  return code
end

-- The same for a long word of running text, such as a DOI or an identifier like arXiv:2310.07923.
local LONG_WORD = 14

function Str(str)
  if count_letters(str.text) < LONG_WORD then
    return nil
  end
  str.text = str.text:gsub("([/:._])(%w)", "%1" .. BREAK_OPPORTUNITY .. "%2")
  return str
end
