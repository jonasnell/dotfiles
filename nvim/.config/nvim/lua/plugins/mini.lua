vim.pack.add { 'https://github.com/nvim-mini/mini.nvim' }

-- [[ Icons ]]
if vim.g.have_nerd_font then
  local icons = require('mini.icons')
  icons.setup()
  icons.mock_nvim_web_devicons()
end

-- [[ Textobjects & Editing ]]
local ai = require('mini.ai')
ai.setup {
  -- Avoid conflicts with Neovim 0.12's built-in incremental selection
  mappings = {
    around_next = 'aa',
    inside_next = 'ii',
  },
  custom_textobjects = {
    -- Restore standard Vim behavior: `ib`/`ab` only matches `()` (not `{}` or `[]`)
    b = false,
    -- Treesitter-powered code textobjects (queries from nvim-treesitter-textobjects)
    f = ai.gen_spec.treesitter { a = '@function.outer', i = '@function.inner' },
    c = ai.gen_spec.treesitter { a = '@class.outer', i = '@class.inner' },
    o = ai.gen_spec.treesitter {
      a = { '@block.outer', '@conditional.outer', '@loop.outer' },
      i = { '@block.inner', '@conditional.inner', '@loop.inner' },
    },
    -- Keep mini.ai's function-call textobject on `u` (usage), like LazyVim
    u = ai.gen_spec.function_call(),
  },
  n_lines = 500,
}

require('mini.surround').setup {
  mappings = {
    add = 'gza',
    delete = 'gzd',
    find = 'gzf',
    find_left = 'gzF',
    highlight = 'gzh',
    replace = 'gzr',
    update_n_lines = 'gzn',
    suffix_last = 'l',
    suffix_next = 'n',
  },
}

require('mini.bufremove').setup()

-- [[ Statusline ]]
local statusline = require('mini.statusline')

local palette = {
  bg = '#262626',
  bg_dark = '#222222',
  pill_bg = '#363537',
  fg_light = '#f7f1ff',
  fg_muted = '#69676c',
  green = '#7bd88f',
  cyan = '#5ad4e6',
  purple = '#948ae3',
  yellow = '#fce566',
  red = '#fc618d',
  orange = '#fd9353',
}

local mode_hl_map = {
  MiniStatuslineModeNormal = 'StatusPillModeNormal',
  MiniStatuslineModeInsert = 'StatusPillModeInsert',
  MiniStatuslineModeVisual = 'StatusPillModeVisual',
  MiniStatuslineModeReplace = 'StatusPillModeReplace',
  MiniStatuslineModeCommand = 'StatusPillModeCommand',
  MiniStatuslineModeOther = 'StatusPillModeOther',
}

local just_saved = false
local save_timer = vim.uv.new_timer()

vim.api.nvim_create_autocmd('BufWritePost', {
  group = vim.api.nvim_create_augroup('statusline-save-indicator', { clear = true }),
  callback = function()
    just_saved = true
    vim.cmd.redrawstatus()
    save_timer:stop()
    save_timer:start(2000, 0, vim.schedule_wrap(function()
      just_saved = false
      vim.cmd.redrawstatus()
    end))
  end,
})

local function set_statusline_hl()
  local hl = vim.api.nvim_set_hl

  hl(0, 'StatusLine', { fg = palette.fg_light, bg = palette.bg })
  hl(0, 'StatusLineNC', { fg = palette.fg_muted, bg = palette.bg })

  local modes = {
    StatusPillModeNormal = palette.green,
    StatusPillModeInsert = palette.cyan,
    StatusPillModeVisual = palette.purple,
    StatusPillModeReplace = palette.red,
    StatusPillModeCommand = palette.yellow,
    StatusPillModeOther = palette.orange,
  }
  for group, color in pairs(modes) do
    hl(0, group, { fg = palette.bg_dark, bg = color, bold = true })
    hl(0, group .. 'Cap', { fg = color, bg = palette.bg })
  end

  hl(0, 'StatusPillDim', { fg = palette.fg_light, bg = palette.pill_bg })
  hl(0, 'StatusPillDimBold', { fg = palette.fg_light, bg = palette.pill_bg, bold = true })
  hl(0, 'StatusPillCyan', { fg = palette.cyan, bg = palette.pill_bg })
  hl(0, 'StatusPillGreen', { fg = palette.green, bg = palette.pill_bg, bold = true })
  hl(0, 'StatusPillYellow', { fg = palette.yellow, bg = palette.pill_bg, bold = true })
  hl(0, 'StatusPillDimCap', { fg = palette.pill_bg, bg = palette.bg })
end

local function pill(body_hl, cap_hl, text)
  if not text or text == '' then return '' end
  return string.format('%%#%s#%%#%s#%s%%#%s#%%#StatusLine#', cap_hl, body_hl, text, cap_hl)
end

statusline.setup {
  use_icons = vim.g.have_nerd_font,
  content = {
    active = function()
      local mode, mode_hl = statusline.section_mode { trunc_width = 60 }
      local git = statusline.section_git { trunc_width = 40 }
      local diff = statusline.section_diff { trunc_width = 75 }
      local diagnostics = statusline.section_diagnostics { trunc_width = 75 }
      local filename = statusline.section_filename { trunc_width = 140 }
      local searchcount = statusline.section_searchcount { trunc_width = 75 }
      local fileinfo = statusline.section_fileinfo { trunc_width = 120 }

      local pill_hl = mode_hl_map[mode_hl] or 'StatusPillModeOther'
      local left = { pill(pill_hl, pill_hl .. 'Cap', mode) }

      local devinfo = table.concat(vim.tbl_filter(function(s) return s ~= '' end, { git, diff, diagnostics }), ' ')
      if devinfo ~= '' then table.insert(left, pill('StatusPillDim', 'StatusPillDimCap', devinfo)) end

      local right = {}
      if just_saved then
        local icon = vim.g.have_nerd_font and '󰄬 ' or ''
        table.insert(right, pill('StatusPillGreen', 'StatusPillDimCap', icon .. 'Saved'))
      end
      if searchcount ~= '' then
        local icon = vim.g.have_nerd_font and ' ' or ''
        table.insert(right, pill('StatusPillYellow', 'StatusPillDimCap', icon .. searchcount))
      end
      if fileinfo ~= '' then table.insert(right, pill('StatusPillCyan', 'StatusPillDimCap', fileinfo)) end
      table.insert(right, pill('StatusPillDimBold', 'StatusPillDimCap', '%l:%v'))

      return table.concat(left, ' ') .. ' %<' .. filename .. ' %=' .. table.concat(right, ' ')
    end,
    inactive = function()
      return '%#StatusLineNC# ' .. statusline.section_filename { trunc_width = 140 } .. ' %='
    end,
  },
}

set_statusline_hl()
vim.api.nvim_create_autocmd('ColorScheme', {
  group = vim.api.nvim_create_augroup('custom-statusline-hl', { clear = true }),
  callback = set_statusline_hl,
})
