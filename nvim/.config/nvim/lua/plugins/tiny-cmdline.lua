vim.pack.add { 'https://github.com/rachartier/tiny-cmdline.nvim' }

local tiny_cmdline = require('tiny-cmdline')

tiny_cmdline.setup {
  width = {
    value = '60%',
    min = 40,
    max = 80,
  },
  position = {
    x = '50%',
    y = '45%',
  },
  native_types = vim.fn.has('nvim-0.13') == 1 and {} or { '/', '?' },
  title = {
    enabled = false,
    pos = 'center',
  },
  on_reposition = tiny_cmdline.adapters.blink,
}
