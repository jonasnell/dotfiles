vim.pack.add { 'https://github.com/rachartier/tiny-inline-diagnostic.nvim' }

require('tiny-inline-diagnostic').setup {
  preset = 'modern',
  options = {
    show_source = {
      enabled = true,
      if_many = true,
    },
    multilines = {
      enabled = true,
      always_show = true,
    },
    overflow = {
      mode = 'wrap',
    },
    override_open_float = true,
  },
}

vim.keymap.set('n', '<leader>ti', function()
  require('tiny-inline-diagnostic').toggle()
  local ok, state = pcall(require, 'tiny-inline-diagnostic.state')
  if ok then
    vim.notify('Inline diagnostics: ' .. (state.user_toggle_state and 'ON' or 'OFF'))
  end
end, { desc = '[T]oggle [I]nline diagnostics' })
