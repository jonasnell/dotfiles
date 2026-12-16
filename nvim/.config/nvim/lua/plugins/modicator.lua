vim.pack.add { 'https://github.com/mawkler/modicator.nvim' }

-- Match the Monokai Pro mode palette used in mini.statusline
local function set_modicator_hl()
  local modes = {
    NormalMode = '#7bd88f',
    InsertMode = '#5ad4e6',
    VisualMode = '#948ae3',
    ReplaceMode = '#fc618d',
    CommandMode = '#fce566',
    SelectMode = '#948ae3',
    TerminalMode = '#fd9353',
    TerminalNormalMode = '#7bd88f',
  }
  for group, fg in pairs(modes) do
    vim.api.nvim_set_hl(0, group, { fg = fg, bold = true })
  end
end

set_modicator_hl()
vim.api.nvim_create_autocmd('ColorScheme', {
  group = vim.api.nvim_create_augroup('custom-modicator-hl', { clear = true }),
  callback = set_modicator_hl,
})

require('modicator').setup {
  show_warnings = false,
  highlights = {
    defaults = {
      bold = true,
      italic = false,
    },
  },
}
