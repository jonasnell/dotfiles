vim.pack.add { 'https://github.com/folke/which-key.nvim' }

require('which-key').setup {
  delay = 500,
  icons = { mappings = vim.g.have_nerd_font },
  spec = {
    { '<leader>b', group = '[B]uffer' },
    { '<leader>c', group = '[C]ode', mode = { 'n', 'x' } },
    { '<leader>f', group = '[F]ind', mode = { 'n', 'x' } },
    { '<leader>g', group = '[G]it', mode = { 'n', 'x' } },
    { '<leader>l', group = '[L]aTeX' },
    { '<leader>s', group = '[S]plit' },
    { '<leader>S', group = '[S]ession' },
    { '<leader>t', group = '[T]oggle' },
    { 'gr', group = 'LSP Actions', mode = { 'n', 'x' } },
    { 'gz', group = 'Surround', mode = { 'n', 'x' } },
  },
}

vim.keymap.set('n', '<leader>?', function()
  require('which-key').show { global = false }
end, { desc = 'Buffer Local Keymaps (which-key)' })
