local ls = require('luasnip')
local s = ls.snippet
local i = ls.insert_node
local fmt = require('luasnip.extras.fmt').fmt
local fmta = require('luasnip.extras.fmt').fmta

return {
  s(
    'map',
    fmt("vim.keymap.set('{}', '{}', {}, {{ desc = '{}' }}){}", { i(1, 'n'), i(2, '<leader>'), i(3), i(4), i(0) })
  ),
  s(
    'au',
    fmta(
      [[
vim.api.nvim_create_autocmd('<>', {
  group = vim.api.nvim_create_augroup('<>', { clear = true }),
  callback = function(ev)
    <>
  end,
})
]],
      { i(1, 'BufEnter'), i(2, 'user-group'), i(0) }
    )
  ),
  s(
    'ft',
    fmta(
      [[
vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('<>', { clear = true }),
  pattern = '<>',
  callback = function(ev)
    <>
  end,
})
]],
      { i(1, 'user-ft'), i(2, 'markdown'), i(0) }
    )
  ),
  s(
    'cmd',
    fmta(
      [[
vim.api.nvim_create_user_command('<>', function(opts)
  <>
end, { desc = '<>' })
]],
      { i(1, 'MyCmd'), i(0), i(2) }
    )
  ),
  s('pack', fmt("vim.pack.add {{ 'https://github.com/{}' }}{}", { i(1, 'owner/repo'), i(0) })),
  s('hl', fmta("vim.api.nvim_set_hl(0, '<>', { <> })<>", { i(1, 'Group'), i(2, "fg = '#f7f1ff'"), i(0) })),
  s(
    'lfn',
    fmt(
      [[
local function {}({})
  {}
end
]],
      { i(1, 'name'), i(2), i(0) }
    )
  ),
  s('req', fmt("local {} = require('{}'){}", { i(1, 'mod'), i(2), i(0) })),
}
