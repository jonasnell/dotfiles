local ls = require('luasnip')
local s = ls.snippet
local i = ls.insert_node
local fmt = require('luasnip.extras.fmt').fmt

return {
  s(
    'def',
    fmt(
      [[
def {}({}) -> {}:
    {}
]],
      { i(1, 'name'), i(2), i(3, 'None'), i(0, 'pass') }
    )
  ),
  s(
    'adef',
    fmt(
      [[
async def {}({}) -> {}:
    {}
]],
      { i(1, 'name'), i(2), i(3, 'None'), i(0, 'pass') }
    )
  ),
  s(
    'cls',
    fmt(
      [[
class {}:
    def __init__(self{}) -> None:
        {}
]],
      { i(1, 'Name'), i(2), i(0, 'pass') }
    )
  ),
  s(
    'dc',
    fmt(
      [[
@dataclass
class {}:
    {}: {}
]],
      { i(1, 'Name'), i(2, 'field'), i(0, 'int') }
    )
  ),
  s(
    'ifm',
    fmt(
      [[
if __name__ == "__main__":
    {}
]],
      { i(0, 'main()') }
    )
  ),
  s(
    'for',
    fmt(
      [[
for {} in {}:
    {}
]],
      { i(1, 'item'), i(2, 'items'), i(0, 'pass') }
    )
  ),
  s(
    'with',
    fmt(
      [[
with {} as {}:
    {}
]],
      { i(1, 'open(path)'), i(2, 'f'), i(0, 'pass') }
    )
  ),
  s(
    'try',
    fmt(
      [[
try:
    {}
except {} as {}:
    {}
]],
      { i(1, 'pass'), i(2, 'Exception'), i(3, 'e'), i(0, 'raise') }
    )
  ),
  s('pf', fmt('print(f"{}"){}', { i(1), i(0) })),
  s('pd', fmt('print(f"{{{}=}}"){}', { i(1, 'var'), i(0) })),
}
