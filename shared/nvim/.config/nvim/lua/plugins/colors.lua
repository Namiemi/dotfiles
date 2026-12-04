return {
  {
    "nvim-mini/mini.hipatterns",
    event = "VeryLazy",
    opts = function()
      local hi = require("mini.hipatterns")
      return {
        highlighters = {
          hex_color = hi.gen_highlighter.hex_color({ priority = 2000 }),
          love_color = {
            pattern = "setColor%s*%(%s*%d[%.%d]*%s*,%s*%d[%.%d]*%s*,%s*%d[%.%d]*",
            group = function(_, _, data)
              local r, g, b = data.full_match:match("(%d[%.%d]*)%s*,%s*(%d[%.%d]*)%s*,%s*(%d[%.%d]*)")
              r, g, b = tonumber(r), tonumber(g), tonumber(b)
              if not (r and g and b) then
                return nil
              end
              local function to255(v)
                return math.floor(math.max(0, math.min(1, v)) * 255 + 0.5)
              end
              local hex = string.format("#%02X%02X%02X", to255(r), to255(g), to255(b))
              return MiniHipatterns.compute_hex_color_group(hex, "bg")
            end,
            extmark_opts = { priority = 2000 },
          },
        },
      }
    end,
  },
}
