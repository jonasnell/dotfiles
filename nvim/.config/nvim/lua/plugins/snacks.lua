vim.pack.add {
  'https://github.com/folke/snacks.nvim',
  'https://github.com/MaximilianLloyd/ascii.nvim',
}

local ascii = require('ascii')

require('snacks').setup {
  lazygit = { enabled = true },
  dashboard = {
    enabled = true,
    sections = {
      { section = 'header', padding = 2 },
      { section = 'keys', gap = 1, padding = 1 },
    },
    preset = {
      header = table.concat(ascii.art.text.neovim.sharp, '\n'),
      keys = {
        { icon = ' ', key = 'f', desc = 'Find File', action = ':Telescope find_files' },
        { icon = ' ', key = 'n', desc = 'New File', action = ':ene | startinsert' },
        { icon = ' ', key = 'g', desc = 'Find Text', action = ':Telescope live_grep' },
        { icon = ' ', key = 'r', desc = 'Recent Files', action = ':Telescope oldfiles' },
        { icon = ' ', key = 'c', desc = 'Config', action = ":lua require('telescope.builtin').find_files({ cwd = vim.fn.stdpath('config') })" },
        { icon = '󰏗 ', key = 'u', desc = 'Update Plugins', action = ':lua vim.pack.update()' },
        { icon = ' ', key = 'm', desc = 'Mason', action = ':Mason' },
        { icon = ' ', key = 'q', desc = 'Quit', action = ':qa' },
      },
    },
  },
}

vim.api.nvim_set_hl(0, 'SnacksDashboardHeader', { fg = '#fd9353' })
vim.api.nvim_set_hl(0, 'SnacksDashboardIcon', { fg = '#7bd88f' })
vim.api.nvim_set_hl(0, 'SnacksDashboardDesc', { fg = '#f7f1ff' })
vim.api.nvim_set_hl(0, 'SnacksDashboardKey', { fg = '#5ad4e6', bold = true })
vim.api.nvim_set_hl(0, 'SnacksDashboardFooter', { fg = '#69676c' })

vim.keymap.set('n', '<leader>gg', function() Snacks.lazygit() end, { desc = 'Open Lazy[G]it' })
