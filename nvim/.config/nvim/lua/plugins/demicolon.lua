vim.pack.add { 'https://github.com/mawkler/demicolon.nvim' }

require('demicolon').setup {
  keymaps = {
    horizontal_motions = false,
    repeat_motions = 'stateful',
    disabled_keys = { 'p', 'I', 'A', 'i' }, -- Allow `]f`/`[f` function jumps to repeat with `;`/`,`
  },
}

-- also repeat native motions (]s/[s, ]S/[S, ]z/[z, etc.)
local repeatability = require('demicolon.repeatability')
local disabled = { p = true, I = true, A = true, i = true }
local opposite = { ['['] = ']', [']'] = '[', ['('] = ')', [')'] = '(', ['{'] = '}', ['}'] = '{' }
local prev_bracket

vim.on_key(function(key, typed)
  local mode = vim.api.nvim_get_mode().mode
  if not (mode == 'n' or mode == 'no' or mode:match '^[vV\22]') then
    prev_bracket = nil
    return
  end
  if key == '' or key ~= typed then return end
  typed = vim.fn.keytrans(typed)

  if prev_bracket then
    local prefix = prev_bracket
    prev_bracket = nil
    if #typed == 1 and not disabled[typed] then
      local k = typed
      repeatability.set_last_move(function(opts)
        local dir = opts.forward and ']' or '['
        local target = dir ~= prefix and (opposite[k] or k) or k
        local cmd = (vim.v.count > 0 and vim.v.count or '') .. dir .. target
        vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(cmd, true, false, true), 'nx', false)
      end, { forward = prefix == ']' })
    end
  elseif typed == '[' or typed == ']' then
    prev_bracket = typed
  end
end)
