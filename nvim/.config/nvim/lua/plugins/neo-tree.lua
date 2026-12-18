vim.pack.add {
  { src = 'https://github.com/nvim-neo-tree/neo-tree.nvim', version = vim.version.range '*' },
  'https://github.com/nvim-lua/plenary.nvim',
  'https://github.com/MunifTanjim/nui.nvim',
}

-- <leader>e: Project / Git root (falls back to cwd)
vim.keymap.set('n', '<leader>e', function()
  local root = vim.fs.root(0, { '.git' }) or vim.uv.cwd()
  require('neo-tree.command').execute { toggle = true, dir = root }
end, { desc = 'Toggle [E]xplorer (Root Dir)', silent = true })

-- <leader>E: Current working directory (cwd)
vim.keymap.set('n', '<leader>E', function()
  require('neo-tree.command').execute { toggle = true, dir = vim.uv.cwd() }
end, { desc = 'Toggle [E]xplorer (cwd)', silent = true })

require('neo-tree').setup {
  window = {
    position = 'left',
    width = 35,
    mappings = {
      ['<space>'] = 'none', -- Keep <leader> usable while focused inside neo-tree
      ['\\'] = 'close_window',
    },
  },
  filesystem = {
    bind_to_cwd = false,
    follow_current_file = { enabled = true },
    filtered_items = {
      hide_dotfiles = false,
      hide_gitignored = true,
      hide_by_name = { 'Bilder' },
      hide_by_pattern = {
        '*.aux',
        '*.bbl',
        '*.bcf',
        '*.blg',
        '*.fdb_latexmk',
        '*.fls',
        '*.log',
        '*.nav',
        '*.out',
        '*.run.xml',
        '*.snm',
        '*.synctex.gz',
        '*.toc',
        '*.xdv',
      },
      never_show = { '.git', '.DS_Store' },
    },
    window = {
      mappings = {
        ['H'] = function(state)
          state.filtered_items.hide_dotfiles = not state.filtered_items.hide_dotfiles
          require('neo-tree.sources.filesystem.commands').refresh(state)
        end,
      },
    },
  },
}

local function set_neotree_hl()
  local bg = '#262626'
  vim.api.nvim_set_hl(0, 'NeoTreeNormal', { bg = bg })
  vim.api.nvim_set_hl(0, 'NeoTreeNormalNC', { bg = bg })
  vim.api.nvim_set_hl(0, 'NeoTreeEndOfBuffer', { fg = bg, bg = bg })
  vim.api.nvim_set_hl(0, 'NeoTreeSignColumn', { bg = bg })
  vim.api.nvim_set_hl(0, 'NeoTreeWinSeparator', { fg = '#69676c', bg = bg })
  vim.api.nvim_set_hl(0, 'NeoTreeStatusLine', { fg = '#f7f1ff', bg = bg })
  vim.api.nvim_set_hl(0, 'NeoTreeStatusLineNC', { fg = '#69676c', bg = bg })
end

vim.schedule(set_neotree_hl)
vim.api.nvim_create_autocmd('ColorScheme', {
  group = vim.api.nvim_create_augroup('custom-neotree-hl', { clear = true }),
  callback = set_neotree_hl,
})
