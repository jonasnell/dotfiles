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
  MiniStatuslineModeNormal = 'StatusPillGreen',
  MiniStatuslineModeInsert = 'StatusPillCyan',
  MiniStatuslineModeVisual = 'StatusPillPurple',
  MiniStatuslineModeReplace = 'StatusPillRed',
  MiniStatuslineModeCommand = 'StatusPillYellow',
  MiniStatuslineModeOther = 'StatusPillOrange',
}

local function set_statusline_hl()
  local hl = vim.api.nvim_set_hl

  hl(0, 'StatusLine', { fg = palette.fg_light, bg = palette.bg })
  hl(0, 'StatusLineNC', { fg = palette.fg_muted, bg = palette.bg })

  local accents = {
    Green = palette.green,
    Cyan = palette.cyan,
    Purple = palette.purple,
    Red = palette.red,
    Yellow = palette.yellow,
    Orange = palette.orange,
  }
  for name, color in pairs(accents) do
    hl(0, 'StatusPill' .. name, { fg = palette.bg_dark, bg = color, bold = true })
    hl(0, 'StatusPill' .. name .. 'Cap', { fg = color, bg = palette.bg })
  end

  hl(0, 'StatusPillDim', { fg = palette.fg_light, bg = palette.pill_bg })
  hl(0, 'StatusPillDimBold', { fg = palette.fg_light, bg = palette.pill_bg, bold = true })
  hl(0, 'StatusPillDimCap', { fg = palette.pill_bg, bg = palette.bg })
end

local function pill(body_hl, cap_hl, text)
  if not text or text == '' then return '' end
  return string.format('%%#%s#%%#%s#%s%%#%s#%%#StatusLine#', cap_hl, body_hl, text, cap_hl)
end

local function split_pill(accent, icon, text, bold)
  if not text or text == '' then return '' end
  local body_hl = bold and 'StatusPillDimBold' or 'StatusPillDim'
  if not vim.g.have_nerd_font or not icon or icon == '' then return pill(body_hl, 'StatusPillDimCap', text) end
  return string.format('%%#StatusPill%sCap#%%#StatusPill%s#%s %%#%s# %s%%#StatusPillDimCap#%%#StatusLine#', accent, accent, icon, body_hl, text)
end

statusline.setup {
  use_icons = vim.g.have_nerd_font,
  content = {
    active = function()
      local mode, mode_hl = statusline.section_mode { trunc_width = 60 }
      local git = vim.trim(statusline.section_git { trunc_width = 40, icon = '' })
      local diff = vim.trim(statusline.section_diff { trunc_width = 75, icon = '' })
      local diagnostics = vim.trim(statusline.section_diagnostics { trunc_width = 75, icon = '' })
      local filename = statusline.section_filename { trunc_width = 140 }
      local searchcount = statusline.section_searchcount { trunc_width = 75 }
      local fileinfo = statusline.section_fileinfo { trunc_width = 120 }

      local pill_hl = mode_hl_map[mode_hl] or 'StatusPillOrange'
      local left = { pill(pill_hl, pill_hl .. 'Cap', mode) }

      local git_info = table.concat(vim.tbl_filter(function(s) return s ~= '' end, { git, diff }), ' ')
      if git_info ~= '' then table.insert(left, split_pill('Green', '', git_info)) end

      local right = {}
      local reg = vim.fn.reg_recording()
      if reg ~= '' then table.insert(right, split_pill('Red', '󰑋', 'REC @' .. reg, true)) end
      if searchcount ~= '' then table.insert(right, split_pill('Yellow', '', searchcount, true)) end
      if diagnostics ~= '' then
        local counts = vim.diagnostic.count(0)
        local accent, icon = 'Cyan', '󰋽'
        if (counts[vim.diagnostic.severity.ERROR] or 0) > 0 then
          accent, icon = 'Red', '󰅚'
        elseif (counts[vim.diagnostic.severity.WARN] or 0) > 0 then
          accent, icon = 'Yellow', '󰀪'
        end
        table.insert(right, split_pill(accent, icon, diagnostics))
      end
      if fileinfo ~= '' then
        local ft = vim.bo.filetype
        local ft_icon = (_G.MiniIcons and ft ~= '') and _G.MiniIcons.get('filetype', ft) or '󰈔'
        fileinfo = fileinfo:gsub('^' .. vim.pesc(ft_icon) .. '%s+', '')
        table.insert(right, split_pill('Cyan', ft_icon, fileinfo))
      end
      table.insert(right, split_pill('Orange', '', '%l:%v', true))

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

vim.api.nvim_create_autocmd({ 'RecordingEnter', 'RecordingLeave' }, {
  group = vim.api.nvim_create_augroup('custom-statusline-recording', { clear = true }),
  callback = function() vim.schedule(vim.cmd.redrawstatus) end,
})
