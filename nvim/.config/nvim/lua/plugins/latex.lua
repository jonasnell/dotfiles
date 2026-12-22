vim.g.vimtex_view_general_viewer = 'okular'
vim.g.vimtex_view_general_options = '--unique file:@pdf\\#src:@line@tex'
vim.g.vimtex_quickfix_mode = 0 -- Don't auto-open quickfix
vim.g.vimtex_syntax_conceal = { sections = 1 }
vim.g.vimtex_indent_lists = {}

vim.pack.add { 'https://github.com/lervag/vimtex' }

local function set_tex_math_hl()
  vim.api.nvim_set_hl(0, 'SnacksImageMath', { fg = '#f7f1ff' })
  local style = { fg = '#f7f1ff', italic = true }
  for _, group in ipairs {
    'texMathZone',
    'texMathZoneTI',
    'texMathZoneLI',
    'texMathSuper',
    'texMathSub',
    'texMathSuperSub',
    'texMathSymbol',
    'texMathOper',
    'texCmdGreek',
  } do
    vim.api.nvim_set_hl(0, group, style)
  end
end

set_tex_math_hl()
vim.api.nvim_create_autocmd('ColorScheme', {
  group = vim.api.nvim_create_augroup('custom-tex-math-hl', { clear = true }),
  callback = set_tex_math_hl,
})

vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('user-latex', { clear = true }),
  pattern = { 'tex', 'plaintex' },
  callback = function(ev)
    vim.opt_local.spell = true
    vim.opt_local.conceallevel = 2

    -- Keep \item literal while keeping fancy (\dots, etc.) enabled
    vim.schedule(function()
      if not vim.api.nvim_buf_is_valid(ev.buf) then return end
      set_tex_math_hl()
      vim.api.nvim_buf_call(ev.buf, function()
        pcall(vim.api.nvim_command, 'syntax clear texCmdItem')
        vim.cmd 'syntax match texCmdItem "\\%#=1\\\\item\\>" nextgroup=texItemLabel'
      end)
    end)

    vim.keymap.set('n', '<leader>tr', function()
      vim.wo.conceallevel = vim.wo.conceallevel == 0 and 2 or 0
      vim.notify('LaTeX render: ' .. (vim.wo.conceallevel > 0 and 'ON' or 'OFF'))
    end, { buf = ev.buf, desc = '[T]oggle [R]ender' })

    vim.keymap.set('n', '<leader>p', require('plugins.markdown').paste_image_or_text, {
      buf = ev.buf,
      desc = 'Paste from clipboard (image -> ./figures)',
    })

    -- Show $$ only while cursor is inside display math
    local shown = false
    vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
      group = vim.api.nvim_create_augroup('user-latex-dd-' .. ev.buf, { clear = true }),
      buf = ev.buf,
      callback = function()
        if vim.fn.exists '*vimtex#syntax#in' ~= 1 then return end
        local inside = vim.fn['vimtex#syntax#in']('texMathZoneTD') == 1
          or vim.fn['vimtex#syntax#in']('texMathDelimZoneTD') == 1
        if inside == shown then return end
        shown = inside
        pcall(vim.api.nvim_command, 'syntax clear texMathZoneTD')
        vim.cmd(
          'syntax region texMathZoneTD matchgroup=texMathDelimZoneTD start="\\$\\$" end="\\$\\$" contains=@texClusterMath keepend'
            .. (inside and '' or ' concealends')
        )
      end,
    })
  end,
})

local M = {}

-- [[ Math zone detection ]]
function M.math_zone(offset)
  local ft = vim.bo.filetype
  if ft == 'tex' or ft == 'plaintex' then
    if vim.fn.exists '*vimtex#syntax#in_mathzone' ~= 1 then return nil end
    local lnum, col
    if offset and offset > 0 then
      local pos = vim.api.nvim_win_get_cursor(0)
      lnum = pos[1]
      local before = pos[2] - offset
      if before <= 0 then
        lnum = lnum - 1
        while lnum >= 1 and vim.fn.getline(lnum):match '^%s*$' do
          lnum = lnum - 1
        end
        if lnum < 1 then return nil end
        before = #vim.fn.getline(lnum)
      end
      -- vimtex#syntax#stack subtracts 1 in insert mode
      col = before + (vim.fn.mode() == 'i' and 1 or 0)
    end
    local in_mz = lnum and vim.fn['vimtex#syntax#in_mathzone'](lnum, col) or vim.fn['vimtex#syntax#in_mathzone']()
    if in_mz == 1 then
      local function in_syn(group)
        return (lnum and vim.fn['vimtex#syntax#in'](group, lnum, col) or vim.fn['vimtex#syntax#in'](group)) == 1
      end
      local is_display = in_syn 'texMathZoneTD'
        or in_syn 'texMathZoneLD'
        or in_syn 'texMathZoneEnv'
        or in_syn 'texMathZoneEnvStarred'
      return is_display and 'display' or 'inline'
    end
    return nil
  end

  local pos = vim.api.nvim_win_get_cursor(0)
  local row = pos[1]
  local col = math.max(0, pos[2] - (offset or 0))
  local lines = vim.api.nvim_buf_get_lines(0, 0, row, false)
  if #lines == 0 then return nil end

  lines[#lines] = lines[#lines]:sub(1, col)

  local in_fence = false
  local fence_char = nil
  local open_delim = 0 -- 0 = text, 1 = $, 2 = $$
  local in_code = false
  local text_depth = 0

  for _, line in ipairs(lines) do
    local fc = line:match '^%s*(```+)' or line:match '^%s*(~~~+)'
    if fc then
      local ch = fc:sub(1, 1)
      if not in_fence then
        in_fence = true
        fence_char = ch
        open_delim = 0
        in_code = false
        text_depth = 0
      elseif ch == fence_char then
        in_fence = false
        fence_char = nil
      end
    elseif not in_fence then
      if open_delim == 1 and line:match '^%s*$' then
        open_delim = 0
        text_depth = 0
      end

      local i = 1
      local len = #line
      while i <= len do
        local c = line:sub(i, i)
        if in_code then
          if c == '`' then in_code = false end
          i = i + 1
        elseif c == '\\' then
          if open_delim > 0 and text_depth == 0 then
            local cmd = line:match('^\\text%a*%{', i)
            if cmd then
              text_depth = 1
              i = i + #cmd
            else
              i = i + 2
            end
          else
            i = i + 2
          end
        elseif text_depth > 0 then
          if c == '{' then
            text_depth = text_depth + 1
          elseif c == '}' then
            text_depth = text_depth - 1
          end
          i = i + 1
        elseif open_delim == 0 and c == '`' then
          in_code = true
          i = i + 1
        elseif c == '$' then
          local dbl = line:sub(i + 1, i + 1) == '$'
          if open_delim == 0 then
            open_delim = dbl and 2 or 1
            i = i + open_delim
          elseif open_delim == 1 then
            open_delim = 0
            i = i + 1
          elseif dbl then
            open_delim = 0
            i = i + 2
          else
            i = i + 1
          end
        else
          i = i + 1
        end
      end
    end
  end

  if in_fence or in_code or text_depth > 0 then return nil end
  if open_delim == 1 then return 'inline' end
  if open_delim == 2 then return 'display' end
  return nil
end

function M.in_math(_, trigger) return M.math_zone(trigger and #trigger or 0) ~= nil end
function M.in_display_math(_, trigger) return M.math_zone(trigger and #trigger or 0) == 'display' end
function M.in_text(_, trigger) return M.math_zone(trigger and #trigger or 0) == nil end

local function in_block_math()
  local ok, node = pcall(vim.treesitter.get_node, { ignore_injections = false })
  if ok and node then
    local cur = node
    while cur do
      local t = cur:type()
      if t == 'displayed_equation' or t == 'math_environment' then return true end
      cur = cur:parent()
    end
  end
  return M.math_zone(0) == 'display'
end

-- Skip inline $...$ in snacks.image (render-markdown / VimTeX handle inline Unicode math)
-- and float-preview the active block equation on hover in Normal and Insert mode
local ok_snacks_doc, snacks_doc = pcall(require, 'snacks.image.doc')
if ok_snacks_doc then
  local orig_img = snacks_doc._img
  snacks_doc._img = function(ctx)
    local node = (ctx.pos or ctx.content) and (ctx.pos or ctx.content).node
    if node and node:type() == 'inline_formula' then return end
    return orig_img(ctx)
  end

  vim.api.nvim_create_autocmd('FileType', {
    group = vim.api.nvim_create_augroup('user-math-hover', { clear = true }),
    pattern = { 'markdown', 'tex', 'plaintex' },
    callback = function(ev)
      vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
        buf = ev.buf,
        callback = function()
          if not in_block_math() then return end
          if vim.fn.mode() ~= 'n' then snacks_doc.hover_close() end
          Snacks.image.hover()
        end,
      })
      vim.api.nvim_create_autocmd('CursorMovedI', {
        buf = ev.buf,
        callback = function()
          if not in_block_math() then snacks_doc.hover_close() end
        end,
      })
    end,
  })
end

-- Let LuaSnip handle brackets and quotes in math mode
local ok_npairs, npairs = pcall(require, 'nvim-autopairs')
if ok_npairs then
  local function not_in_math()
    local ft = vim.bo.filetype
    if ft ~= 'markdown' and ft ~= 'tex' and ft ~= 'plaintex' then return true end
    return M.math_zone(0) == nil
  end

  for _, ch in ipairs { '"', '(', '[', '{' } do
    for _, rule in ipairs(npairs.get_rules(ch)) do
      rule:with_pair(not_in_math)
    end
  end
end

return M
