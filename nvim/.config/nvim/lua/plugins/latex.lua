-- Configure VimTeX before loading the plugin
vim.g.vimtex_view_general_viewer = 'okular'
vim.g.vimtex_view_general_options = '--unique file:@pdf\\#src:@line@tex'
vim.g.vimtex_quickfix_mode = 0 -- Open quickfix manually via <leader>le instead of auto-popping
vim.g.vimtex_syntax_conceal_disable = 0

vim.pack.add { 'https://github.com/lervag/vimtex' }

local M = {}

--- Determine whether the cursor is in a math zone ('inline', 'display', or nil).
--- Uses VimTeX in .tex buffers and a lightweight scanner in Markdown buffers.
---@param offset? integer bytes before cursor to exclude (e.g. matched trigger length)
---@return 'inline'|'display'|nil
function M.math_zone(offset)
  local ft = vim.bo.filetype
  if ft == 'tex' or ft == 'plaintex' then
    if vim.fn.exists('*vimtex#syntax#in_mathzone') == 1 and vim.fn['vimtex#syntax#in_mathzone']() == 1 then
      local is_display = vim.fn['vimtex#syntax#in']('texMathZoneTD') == 1
        or vim.fn['vimtex#syntax#in']('texMathZoneLD') == 1
        or vim.fn['vimtex#syntax#in']('texMathZoneEnv') == 1
        or vim.fn['vimtex#syntax#in']('texMathZoneEnvStarred') == 1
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

-- Let LuaSnip handle `"`, `(`, `[`, `{` inside math mode so Tab jumps out cleanly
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
