--[[
  Book index terms.

  Mark a term where it is discussed:

      [Weibull distribution]{.idx}
      [MLE]{.idx key="parameter estimation!MLE"}

  The key defaults to the span's text. Use `key` to file a term under a
  different heading, and `!` to make a subentry. A span whose content is
  inline code (e.g. [`plotly_wblr()`]{.idx}) is shown in code font.

  In PDF output each mark becomes a LaTeX \index{} entry, which imakeidx turns
  into a page-numbered index. In other formats the mark is removed and only the
  text remains; scripts/build-index.R builds the HTML/EPUB index from the same
  marks. Don't mark terms inside headings: \index{} breaks there in LaTeX.
]]

local function is_latex()
  if quarto and quarto.doc and quarto.doc.is_format then
    return quarto.doc.is_format("latex")
  end
  return FORMAT:match("latex") ~= nil
end

local function latex_escape(s)
  return (s:gsub("[\\{}$&#^_%%~]", function(c)
    if c == "\\" then return "\\textbackslash{}" end
    if c == "^" then return "\\^{}" end
    if c == "~" then return "\\~{}" end
    return "\\" .. c
  end))
end

-- Build one makeindex level: "sortkey@display".
local function index_level(text, as_code)
  local display = latex_escape(text)
  if as_code then display = "\\texttt{" .. display .. "}" end
  -- Sort case-insensitively and ignore leading punctuation, as build-index.R does
  local sort_key = text:lower():gsub("^[^%w]+", "")
  return sort_key .. "@" .. display
end

local function is_code_only(inlines)
  return #inlines == 1 and inlines[1].t == "Code"
end

function Span(span)
  if not span.classes:includes("idx") then return nil end

  if not is_latex() then
    return span.content
  end

  local key = span.attributes["key"] or pandoc.utils.stringify(span.content)
  local code = span.attributes["key"] == nil and is_code_only(span.content)

  local levels = {}
  for part in key:gmatch("[^!]+") do
    table.insert(levels, index_level(part, code))
  end

  local result = pandoc.List(span.content)
  result:insert(pandoc.RawInline("latex", "\\index{" .. table.concat(levels, "!") .. "}"))
  return result
end
