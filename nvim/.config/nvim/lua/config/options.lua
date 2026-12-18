-- [[ Leader & Globals ]]
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '
vim.g.have_nerd_font = true

-- [[ UI & Appearance ]]
vim.o.number = true
vim.o.relativenumber = true
vim.o.signcolumn = 'yes'
vim.o.cursorline = true
vim.o.scrolloff = 10
vim.o.smoothscroll = true
vim.o.showmode = false
vim.o.showcmd = false
vim.o.showtabline = 0
vim.o.ruler = false
vim.o.laststatus = 3
vim.o.cmdheight = 0
vim.o.report = 99999
vim.o.winborder = 'rounded'
vim.o.fillchars = 'eob: '
vim.opt.guicursor:append 'a:blinkwait1-blinkoff1-blinkon1'

-- [[ Indentation ]]
vim.o.tabstop = 2
vim.o.shiftwidth = 2
vim.o.softtabstop = 2
vim.o.expandtab = true
vim.o.breakindent = true

-- [[ Search & Replace ]]
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.inccommand = 'split'

-- [[ Splits & Behavior ]]
vim.o.splitright = true
vim.o.splitbelow = true
vim.o.mouse = 'a'
vim.o.undofile = true
vim.o.confirm = true
vim.o.updatetime = 250
vim.o.timeoutlen = 300

-- [[ Spell checking ]]
vim.opt.spelllang = { 'en_us', 'de_de' }
vim.opt.spelloptions = 'camel'
vim.o.spellcapcheck = ''
vim.o.spellfile = vim.fn.stdpath 'data' .. '/site/spell/user.utf-8.add'

-- [[ Diagnostics ]]
vim.diagnostic.config {
  update_in_insert = false,
  severity_sort = true,
  float = { border = 'rounded', source = 'if_many', focus_id = 'diagnostic' },
  signs = vim.g.have_nerd_font and {
    text = {
      [vim.diagnostic.severity.ERROR] = ' ',
      [vim.diagnostic.severity.WARN] = ' ',
      [vim.diagnostic.severity.INFO] = ' ',
      [vim.diagnostic.severity.HINT] = '󰌵 ',
    },
  } or true,
  underline = { severity = { min = vim.diagnostic.severity.WARN } },
  virtual_text = false,  -- Handled by tiny-inline-diagnostic.nvim
  virtual_lines = false, -- Show diagnostics underneath the line
  jump = {
    -- Auto-open float when jumping with `[d` and `]d`
    on_jump = function(_, bufnr)
      vim.diagnostic.open_float {
        bufnr = bufnr,
        scope = 'cursor',
        focus = false,
      }
    end,
  },
}

-- [[ Messages & Cmdline (UI2) ]]
vim.opt.messagesopt:append { 'maxheight:50', 'timeout:2000' }

local ui2 = require('vim._core.ui2')
ui2.enable {
  enable = true,
  msg = {
    targets = 'msg',
    dialog = { height = 0.5 },
    msg = { height = 0.5 },
    pager = { height = 1 },
  },
}

-- Suppress per-step undo/redo counts while keeping boundary notices ("Already at oldest/newest change")
if ui2.msg then
  local orig_msg_show = ui2.msg.msg_show
  ui2.msg.msg_show = function(kind, content, replace_last, history, append, id, trigger)
    if kind == 'undo' then
      local chunks = {}
      for _, chunk in ipairs(content) do chunks[#chunks + 1] = chunk[2] end
      local text = table.concat(chunks)
      if text:match('; before #') or text:match('; after #') then return end
    end
    return orig_msg_show(kind, content, replace_last, history, append, id, trigger)
  end
end
