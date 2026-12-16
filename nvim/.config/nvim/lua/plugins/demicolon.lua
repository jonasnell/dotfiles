vim.pack.add { 'https://github.com/mawkler/demicolon.nvim' }

require('demicolon').setup {
  keymaps = {
    horizontal_motions = false,
    repeat_motions = 'stateful',
    disabled_keys = { 'p', 'I', 'A', 'i' }, -- Allow `]f`/`[f` function jumps to repeat with `;`/`,`
  },
}
