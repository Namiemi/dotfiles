-- Syntax colors: a mix of the wallpaper (pywal) and SynthWave '84.
--
-- * 2 "main" colors come from the current pywal palette and change with the
--   wallpaper: main[1] for variables/properties, main[2] for keywords/operators.
-- * Fixed SynthWave '84 accents (taken from the VS Code theme) for functions,
--   strings, numbers/constants, types, tags, attributes and comments.
--
-- Only syntax highlight groups are touched; background and UI stay pywal.
-- Hooked up from config/options.lua; remove that line to go back to plain pywal.

local M = {}

local accents = {
  func = "#36f9f6",
  string = "#ff8b39",
  constant = "#f97e72",
  type = "#fe4450",
  tag = "#72f1b8",
  attribute = "#fede5d",
  comment = "#848bbd",
}

-- Color math in OKLab, where distances match how different colors look.
local function to_linear(c)
  return c <= 0.04045 and c / 12.92 or ((c + 0.055) / 1.055) ^ 2.4
end
local function from_linear(c)
  c = math.max(0, math.min(1, c))
  return c <= 0.0031308 and c * 12.92 or 1.055 * c ^ (1 / 2.4) - 0.055
end

local function oklab(hex)
  local r = to_linear(tonumber(hex:sub(2, 3), 16) / 255)
  local g = to_linear(tonumber(hex:sub(4, 5), 16) / 255)
  local b = to_linear(tonumber(hex:sub(6, 7), 16) / 255)
  local l = (0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b) ^ (1 / 3)
  local m = (0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b) ^ (1 / 3)
  local s = (0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b) ^ (1 / 3)
  return {
    L = 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
    a = 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
    b = 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s,
  }
end

local function to_hex(lab)
  local l = (lab.L + 0.3963377774 * lab.a + 0.2158037573 * lab.b) ^ 3
  local m = (lab.L - 0.1055613458 * lab.a - 0.0638541728 * lab.b) ^ 3
  local s = (lab.L - 0.0894841775 * lab.a - 1.2914855480 * lab.b) ^ 3
  local r = 4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s
  local g = -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s
  local b = -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s
  return string.format(
    "#%02x%02x%02x",
    math.floor(from_linear(r) * 255 + 0.5),
    math.floor(from_linear(g) * 255 + 0.5),
    math.floor(from_linear(b) * 255 + 0.5)
  )
end

local function chroma(lab)
  return math.sqrt(lab.a ^ 2 + lab.b ^ 2)
end

local function distance(x, y)
  local a, b = oklab(x), oklab(y)
  return math.sqrt((a.L - b.L) ^ 2 + (a.a - b.a) ^ 2 + (a.b - b.b) ^ 2)
end

local CLASH = 0.09 -- closer than this to an accent looks like the same color
local APART = 0.12 -- main colors must be at least this far apart
local MIN_CHROMA = 0.05 -- below this a color reads as grey/near-white

local function min_accent_distance(hex)
  local d = math.huge
  for _, a in pairs(accents) do
    d = math.min(d, distance(hex, a))
  end
  return d
end

-- Rotate the hue just enough to stop looking like an accent.
local function nudge(hex)
  local lab = oklab(hex)
  local c, h = chroma(lab), math.atan2(lab.b, lab.a)
  for step = 2, 90, 2 do
    for _, sign in ipairs({ 1, -1 }) do
      local hh = h + sign * math.rad(step)
      local candidate = to_hex({ L = lab.L, a = c * math.cos(hh), b = c * math.sin(hh) })
      if min_accent_distance(candidate) >= CLASH then
        return candidate
      end
    end
  end
  return hex
end

-- Pick the 2 main colors from pywal's accent colors (color1..color6).
function M.pick(colors)
  local bg = oklab(colors.background)
  local candidates = {}
  for i = 1, 6 do
    local hex = colors["color" .. i]
    if hex and hex:match("^#%x%x%x%x%x%x$") then
      local lab = oklab(hex)
      if chroma(lab) >= MIN_CHROMA and math.abs(lab.L - bg.L) >= 0.35 then
        table.insert(candidates, { hex = hex:lower(), chroma = chroma(lab), clash = min_accent_distance(hex) < CLASH })
      end
    end
  end
  table.sort(candidates, function(x, y)
    if x.clash ~= y.clash then
      return not x.clash
    end
    return x.chroma > y.chroma
  end)

  if #candidates == 0 then
    -- No usable wallpaper color: plain text for variables, SynthWave's keyword yellow.
    return colors.foreground, accents.attribute, false
  end

  local main1 = candidates[1].clash and nudge(candidates[1].hex) or candidates[1].hex
  for i = 2, #candidates do
    local hex = candidates[i].clash and nudge(candidates[i].hex) or candidates[i].hex
    if distance(hex, main1) >= APART then
      return main1, hex, false
    end
  end
  return main1, main1, true -- one usable color: keywords become bold
end

local function hl(name, def)
  vim.api.nvim_set_hl(0, name, def)
end

function M.apply()
  local ok, core = pcall(require, "pywal16.core")
  if not ok then
    return
  end
  local colors = core.get_colors()
  local main1, main2, bold_keywords = M.pick(colors)
  M.main, M.bold_keywords = { main1, main2 }, bold_keywords

  -- main 1: variables and properties
  for _, g in ipairs({ "@variable", "@variable.member", "@property", "@markup.list" }) do
    hl(g, { fg = main1 })
  end
  hl("@variable.parameter", { fg = main1, italic = true })
  for level = 1, 6 do
    hl("@markup.heading." .. level, { fg = main1, bold = true })
  end
  hl("@markup.heading", { fg = main1, bold = true })

  -- main 2: keywords and operators
  for _, g in ipairs({
    "@keyword", "@keyword.function", "@keyword.return", "@keyword.conditional",
    "@keyword.conditional.ternary", "@keyword.repeat", "@keyword.operator",
    "@keyword.exception", "@keyword.coroutine", "@keyword.modifier", "@keyword.type",
    "@keyword.debug", "@keyword.storage", "@operator",
  }) do
    hl(g, { fg = main2, bold = bold_keywords })
  end
  hl("@markup.strong", { fg = main2, bold = true })
  hl("@markup.italic", { fg = main2, italic = true })

  -- fixed SynthWave accents
  for _, g in ipairs({
    "@function", "@function.call", "@function.method", "@function.method.call",
    "@function.builtin", "@function.macro", "@constructor", "@string.escape", "@tag.delimiter",
  }) do
    hl(g, { fg = accents.func })
  end
  for _, g in ipairs({ "@string", "@string.special", "@character" }) do
    hl(g, { fg = accents.string })
  end
  for _, g in ipairs({
    "@number", "@number.float", "@boolean", "@constant", "@constant.builtin",
    "@constant.macro", "@string.regexp", "@character.special",
  }) do
    hl(g, { fg = accents.constant })
  end
  for _, g in ipairs({ "@type", "@type.builtin", "@type.definition" }) do
    hl(g, { fg = accents.type })
  end
  hl("@variable.builtin", { fg = accents.type, bold = true })
  for _, g in ipairs({
    "@tag", "@tag.builtin", "@keyword.import", "@keyword.export", "@keyword.directive",
    "@keyword.directive.define", "@property.css", "@markup.link.url", "@markup.quote",
  }) do
    hl(g, { fg = accents.tag })
  end
  hl("@markup.raw", { fg = accents.tag, italic = true })
  hl("@tag.attribute", { fg = accents.attribute })
  hl("@markup.link.label", { fg = accents.attribute })
  for _, g in ipairs({ "@comment", "@comment.documentation", "@string.documentation" }) do
    hl(g, { fg = accents.comment, italic = true })
  end
  for _, g in ipairs({ "@punctuation.bracket", "@punctuation.delimiter", "@punctuation.special" }) do
    hl(g, { fg = colors.foreground })
  end

  -- Language server labels follow the same roles.
  for lsp, target in pairs({
    function_ = "@function", method = "@function.method", parameter = "@variable.parameter",
    property = "@property", class = "@type", interface = "@type", type = "@type",
    enum = "@type", typeParameter = "@type", enumMember = "@constant", keyword = "@keyword",
    namespace = "@module",
  }) do
    hl("@lsp.type." .. lsp:gsub("_$", ""), { link = target })
  end
  hl("@lsp.type.variable", {}) -- let treesitter tell constants from variables
end

function M.setup()
  vim.api.nvim_create_autocmd("ColorScheme", {
    pattern = "pywal16",
    group = vim.api.nvim_create_augroup("synthwave_mix", { clear = true }),
    callback = M.apply,
  })
end

return M
