vim.pack.add {
  'https://github.com/stevearc/oil.nvim',
  'https://github.com/refractalize/oil-git-status.nvim',
}

require('oil').setup {
  -- Keep neo-tree in charge of netrw / `nvim .`; open oil explicitly with `-`
  default_file_explorer = false,
  delete_to_trash = true,
  skip_confirm_for_simple_edits = true,
  watch_for_changes = true,
  win_options = {
    signcolumn = 'yes:2',
  },
  view_options = {
    show_hidden = true,
  },
  keymaps = {
    -- Free keys used globally by vim-tmux-navigator and <C-s> save
    ['<C-h>'] = false,
    ['<C-l>'] = false,
    ['<C-s>'] = false,
    ['<leader>sv'] = { 'actions.select', opts = { vertical = true } },
    ['<leader>sh'] = { 'actions.select', opts = { horizontal = true } },
  },
}

require('oil-git-status').setup()

vim.keymap.set('n', '-', '<cmd>Oil<CR>', { desc = 'Open parent directory (Oil)' })
