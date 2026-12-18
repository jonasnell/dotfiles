-- Signature:
--   vim.api.nvim_create_autocmd(event, opts)
--
-- Common Events (string or table):
--   'FileType'   'BufEnter'   'BufWritePre'   'TextYankPost'   'LspAttach'
--
-- Opts:
--   group    = vim.api.nvim_create_augroup('name', { clear = true })
--   pattern  = Glob/filetype filter (e.g. '*.lua', { 'md', 'txt' }; default '*')
--   buf      = Buffer-local bufnr (mutually exclusive with `pattern`)
--   callback = function(ev) ... end  (ev.buf, ev.match, ev.file)
--   command  = Vim Ex command string (alternative to `callback`)
--   desc     = 'Description'
--   once     = true (run once, then delete)
--
-- Example:
--   vim.api.nvim_create_autocmd('FileType', {
--     group = vim.api.nvim_create_augroup('my-group', { clear = true }),
--     pattern = 'markdown',
--     command = 'setlocal wrap',
--   })

-- Highlight when yanking (copying) text
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
  callback = function() vim.hl.hl_op() end,
})

-- Don't auto-continue comments when pressing o/O in normal mode
vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('disable-auto-comment', { clear = true }),
  callback = function() vim.opt_local.formatoptions:remove { 'o' } end,
})

-- Toggle relative line numbers off in Insert mode and inactive windows
local numtoggle = vim.api.nvim_create_augroup('user-numbertoggle', { clear = true })
vim.api.nvim_create_autocmd({ 'BufEnter', 'FocusGained', 'InsertLeave', 'WinEnter' }, {
  group = numtoggle,
  callback = function() if vim.wo.number and vim.fn.mode() ~= 'i' then vim.wo.relativenumber = true end end,
})
vim.api.nvim_create_autocmd({ 'BufLeave', 'FocusLost', 'InsertEnter', 'WinLeave' }, {
  group = numtoggle,
  callback = function() if vim.wo.number then vim.wo.relativenumber = false end end,
})
