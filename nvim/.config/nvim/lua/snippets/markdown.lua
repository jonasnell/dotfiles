local ls = require('luasnip')
local s = ls.snippet
local sn = ls.snippet_node
local t = ls.text_node
local i = ls.insert_node
local d = ls.dynamic_node
local fmt = require('luasnip.extras.fmt').fmt

local in_text = require('plugins.latex').in_text

return {
  s({ trig = 'wsk', wordTrig = true, priority = 1500 }, t 'Wahrscheinlichkeit', { condition = in_text }),
  s(
    { trig = '^(?:(#{1,6})|([1-6])#)(\\S*)[ \\t]*', trigEngine = 'ecma', wordTrig = false, hidden = true },
    d(1, function(_, snip)
      local c1, c2, slide = snip.captures[1], snip.captures[2], snip.captures[3]
      local hashes = (c1 and c1 ~= '') and c1 or string.rep('#', tonumber(c2) or 1)
      if slide and slide ~= '' then
        return sn(nil, fmt('{} {} ({})\n- {}', { t(hashes), i(1), t(slide), i(2) }))
      end
      return sn(nil, fmt('{} {} ({})\n- {}', { t(hashes), i(2), i(1), i(3) }))
    end),
    { condition = in_text }
  ),
  s('code', fmt('```{}\n{}\n```{}', { i(1), i(2), i(0) }), { condition = in_text }),
  s('link', fmt('[{}]({}){}', { i(1, 'text'), i(2, 'url'), i(0) }), { condition = in_text }),
}
