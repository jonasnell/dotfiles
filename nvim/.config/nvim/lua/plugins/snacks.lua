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
        {
          icon = ' ',
          key = 's',
          desc = 'Restore Session',
          action = function()
            local loaded = false
            local id = vim.api.nvim_create_autocmd('User', {
              pattern = 'PersistenceLoadPre',
              once = true,
              callback = function() loaded = true end,
            })
            require('persistence').load()
            pcall(vim.api.nvim_del_autocmd, id)
            if not loaded then vim.notify('No saved session for this directory', vim.log.levels.INFO) end
          end,
        },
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
