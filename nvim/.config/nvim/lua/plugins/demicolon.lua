vim.pack.add { 'https://github.com/mawkler/demicolon.nvim' }

require('demicolon').setup {
  keymaps = {
    horizontal_motions = false,
    repeat_motions = 'stateful',
  },
}
