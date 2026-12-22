vim.pack.add {
  'https://github.com/folke/snacks.nvim',
  'https://github.com/MaximilianLloyd/ascii.nvim',
}

local ascii = require('ascii')

require('snacks').setup {
  lazygit = { enabled = true },
  zen = {
    center = false,
    toggles = { dim = false },
    win = {
      width = 0,
      backdrop = false,
    },
    on_open = function() if vim.env.TMUX then vim.system { 'tmux', 'set', '-g', 'status', 'off' } end end,
    on_close = function() if vim.env.TMUX then vim.system { 'tmux', 'set', '-g', 'status', 'on' } end end,
  },
  image = {
    enabled = true,
    -- Let Okular handle pdfs
    formats = { 'png', 'jpg', 'jpeg', 'gif', 'bmp', 'webp', 'tiff', 'heic', 'avif', 'mp4', 'mov', 'avi', 'mkv', 'webm', 'icns' },
    doc = {
      enabled = true,
      inline = true,
      float = true,
      max_width = 80,
      max_height = 40,
      -- Stop math rendering from covering blocks on updates (popup handled in plugins/latex.lua instead)
      on_update_pre = function(p)
        if not (p.opts.inline and p.opts.conceal and p.opts.range and p.buf == vim.api.nvim_get_current_buf()) then return end
        local line = vim.api.nvim_win_get_cursor(0)[1]
        p.hidden = line >= p.opts.range[1] and line <= p.opts.range[3]
      end,
    },
    math = {
      enabled = true,
      latex = {
        font_size = 'normalsize',
        packages = { 'amsmath', 'amssymb', 'amsfonts', 'amscd', 'mathtools' },
      },
    },
  },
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

-- snacks.image only checks `tmux show -g extended-keys` for "on$", so with
-- `extended-keys always` TermResponse never fires and detection times out.
if vim.env.TMUX then
  local res = vim.system({ 'tmux', 'display-message', '-p', '#{client_termname}' }, { text = true }):wait()
  local term = res.code == 0 and vim.trim(res.stdout or ''):gsub('^xterm%-', '') or ''
  if term == '' and vim.env.KITTY_WINDOW_ID then term = 'kitty' end
  if term ~= '' then
    local terminal = require('snacks.image.terminal')
    terminal._terminal = { terminal = term, version = 'tmux' }
    terminal.transform = function(data)
      return ('\027Ptmux;' .. data:gsub('\027', '\027\027')) .. '\027\\'
    end
  end
end

vim.api.nvim_set_hl(0, 'SnacksDashboardHeader', { fg = '#fd9353' })
vim.api.nvim_set_hl(0, 'SnacksDashboardIcon', { fg = '#7bd88f' })
vim.api.nvim_set_hl(0, 'SnacksDashboardDesc', { fg = '#f7f1ff' })
vim.api.nvim_set_hl(0, 'SnacksDashboardKey', { fg = '#5ad4e6', bold = true })
vim.api.nvim_set_hl(0, 'SnacksDashboardFooter', { fg = '#69676c' })

vim.keymap.set('n', '<leader>gg', function() Snacks.lazygit() end, { desc = 'Open Lazy[G]it' })
vim.keymap.set('n', '<leader>tz', function() Snacks.zen() end, { desc = '[T]oggle [Z]en mode' })
