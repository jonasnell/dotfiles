vim.pack.add { 'https://github.com/folke/flash.nvim' }

require('flash').setup {
  modes = {
    search = { enabled = false },
    char = {
      enabled = true,
      jump_labels = false,
      multi_line = false,
      highlight = {
        backdrop = false,
        priority = 9000,
      },
    },
  },
}

local function set_flash_hl()
  local hl = { fg = '#fce566', bg = '#222222', bold = true, reverse = true }
  vim.api.nvim_set_hl(0, 'FlashMatch', hl)
  vim.api.nvim_set_hl(0, 'FlashCurrent', hl)
  vim.api.nvim_set_hl(0, 'FlashLabel', hl)
end

vim.schedule(set_flash_hl)
vim.api.nvim_create_autocmd('ColorScheme', {
  group = vim.api.nvim_create_augroup('custom-flash-hl', { clear = true }),
  callback = set_flash_hl,
})

-- Let demicolon repeat flash.nvim's `f`/`F`/`t`/`T` with `;`/`,`
local ok_demi, repeatability = pcall(require, 'demicolon.repeatability')
if ok_demi then
  local char = require('flash.plugins.char')

  local function repeat_flash_char(opts)
    if not char.char then return end
    local is_forward = char.motion == 'f' or char.motion == 't'
    char.jumping = true
    char.jump((opts.forward == is_forward) and ';' or ',')
    vim.schedule(function() char.jumping = false end)
  end

  local orig_char_jump = char.jump
  char.jump = function(key)
    local ret = orig_char_jump(key)
    if char.motions[key] and char.char then
      repeatability.set_last_move(repeat_flash_char, { forward = char.motion == 'f' or char.motion == 't' })
    end
    return ret
  end
end
