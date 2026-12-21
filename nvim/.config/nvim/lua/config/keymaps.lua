-- Signature:
--   vim.keymap.set(mode, lhs, rhs, opts)
--
-- Modes (string or table of strings, e.g. { 'n', 'x' }):
--   'n' = Normal          'i' = Insert          'c' = Command-line
--   'v' = Visual + Select 'x' = Visual only     's' = Select only
--   't' = Terminal        'o' = Operator-pending
--
-- Arguments:
--   lhs  = Keys to press (e.g. '<leader>w', '<C-s>', '<M-j>', '<S-Tab>')
--   rhs  = Action: key sequence ('"+y'), Ex command ('<cmd>w<CR>'), or Lua function
--   opts = Optional table:
--     desc   = 'Description' (shown in which-key)
--     silent = true          (don't echo command in command line)
--     remap  = true          (allow recursive mapping; default is false)
--     expr   = true          (rhs is an expression/function returning keys to run)
--     buf    = true / bufnr  (buffer-local mapping)
--
-- Examples:
--   vim.keymap.set('n', '<leader>w', '<cmd>w<CR>', { desc = 'Save file' })
--   vim.keymap.set({ 'n', 'x' }, '<leader>x', function() print('hi') end, { desc = 'Run Lua', silent = true })

-- [[ General & Files ]]
vim.keymap.set('n', '<Esc>', function()
  vim.cmd.nohlsearch()
  local mc_ns = vim.api.nvim_get_namespaces()['nvim.multicursor']
  if mc_ns then vim.api.nvim_buf_clear_namespace(0, mc_ns, 0, -1) end
end, { desc = 'Clear search highlights and multicursors' })
vim.keymap.set('n', '<leader>w', '<cmd>w<CR>', { desc = '[W]rite file' })
vim.keymap.set({ 'n', 'i', 'x' }, '<C-s>', '<cmd>w<CR>', { desc = 'Save file' })
vim.keymap.set('n', '<leader>q', '<cmd>q<CR>', { desc = '[Q]uit window' })
vim.keymap.set('n', '<leader>Q', '<cmd>qa<CR>', { desc = '[Q]uit all' })

-- [[ Clipboard ]]
vim.keymap.set({ 'n', 'x' }, '<leader>y', '"+y', { desc = 'Yank to clipboard' })
vim.keymap.set('n', '<leader>Y', '"+Y', { desc = 'Yank to end of line to clipboard' })
vim.keymap.set('n', '<leader>a', '<cmd>%y+<CR>', { desc = 'Yank all to clipboard' })

vim.keymap.set({ 'n', 'x' }, '<leader>d', '"+d', { desc = 'Cut to clipboard' })
vim.keymap.set({ 'n', 'x' }, '<leader>D', '"_d', { desc = 'Delete without overwriting register' })

vim.keymap.set('n', '<leader>p', '"+p', { desc = 'Paste after from clipboard' })
vim.keymap.set('n', '<leader>P', '"+P', { desc = 'Paste before from clipboard' })
vim.keymap.set('x', '<leader>p', '"+p', { desc = 'Paste from clipboard' })
vim.keymap.set('x', '<leader>P', '"+P', { desc = 'Paste from clipboard (keep register)' })

-- [[ Editing ]]
vim.keymap.set('i', '<S-Tab>', '<C-d>', { desc = 'Unindent line' })
vim.keymap.set('i', '<C-BS>', '<C-g>u<C-w>', { desc = 'Delete previous word' })
vim.keymap.set('x', '<', '<gv', { desc = 'Indent left and reselect' })
vim.keymap.set('x', '>', '>gv', { desc = 'Indent right and reselect' })
vim.keymap.set('x', 'J', ":m '>+1<CR>gv=gv", { desc = 'Move selection down', silent = true })
vim.keymap.set('x', 'K', ":m '<-2<CR>gv=gv", { desc = 'Move selection up', silent = true })
vim.keymap.set('n', '<leader>r', [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]], { desc = '[R]eplace word under cursor' })

vim.keymap.set('i', ',', ',<c-g>u')
vim.keymap.set('i', '.', '.<c-g>u')
vim.keymap.set('i', ';', ';<c-g>u')

-- [[ Navigation & Scrolling ]]
vim.keymap.set({ 'n', 'x' }, 'j', "v:count == 0 ? 'gj' : 'j'", { desc = 'Move down (wrapped lines)', expr = true, silent = true })
vim.keymap.set({ 'n', 'x' }, 'k', "v:count == 0 ? 'gk' : 'k'", { desc = 'Move up (wrapped lines)', expr = true, silent = true })
vim.keymap.set('n', '<C-u>', '<C-u>zz', { desc = 'Scroll up and center' })
vim.keymap.set('n', '<C-d>', '<C-d>zz', { desc = 'Scroll down and center' })
vim.keymap.set('n', 'n', 'nzzzv', { desc = 'Next search match (centered)' })
vim.keymap.set('n', 'N', 'Nzzzv', { desc = 'Prev search match (centered)' })

-- [[ Buffers ]]
vim.keymap.set('n', '<S-h>', '<cmd>bprevious<CR>', { desc = 'Previous buffer' })
vim.keymap.set('n', '<S-l>', '<cmd>bnext<CR>', { desc = 'Next buffer' })
vim.keymap.set('n', '<leader>bb', '<cmd>e #<CR>', { desc = 'Switch to alternate buffer' })
vim.keymap.set('n', '<leader>bd', function() require('mini.bufremove').delete(0, false) end, { desc = '[B]uffer [D]elete' })
vim.keymap.set('n', '<leader>bD', function() require('mini.bufremove').delete(0, true) end, { desc = '[B]uffer [D]elete (force)' })
vim.keymap.set('n', '<leader>bo', function()
  local current = vim.api.nvim_get_current_buf()
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if buf ~= current and vim.bo[buf].buflisted then
      require('mini.bufremove').delete(buf, false)
    end
  end
end, { desc = 'Delete [O]ther buffers' })

-- [[ Windows & Splits ]]
-- <C-h/j/k/l> are defined in plugins/vim-tmux-navigator.lua

vim.keymap.set('n', '<C-Up>', '<cmd>resize +2<CR>', { desc = 'Increase window height' })
vim.keymap.set('n', '<C-Down>', '<cmd>resize -2<CR>', { desc = 'Decrease window height' })
vim.keymap.set('n', '<C-Left>', '<cmd>vertical resize -2<CR>', { desc = 'Decrease window width' })
vim.keymap.set('n', '<C-Right>', '<cmd>vertical resize +2<CR>', { desc = 'Increase window width' })

vim.keymap.set('n', '<leader>sv', '<C-w>v', { desc = '[S]plit [V]ertically' })
vim.keymap.set('n', '<leader>sh', '<C-w>s', { desc = '[S]plit [H]orizontally' })
vim.keymap.set('n', '<leader>se', '<C-w>=', { desc = '[S]plits [E]qual size' })
vim.keymap.set('n', '<leader>sx', '<C-w>c', { desc = '[S]plit close' })

-- [[ Toggles ]]
vim.keymap.set('n', '<leader>ts', function()
  vim.wo.spell = not vim.wo.spell
  vim.notify('Spell check: ' .. (vim.wo.spell and 'ON' or 'OFF'))
end, { desc = '[T]oggle [S]pell check' })

vim.keymap.set('n', '<leader>tl', function()
  vim.wo.wrap = not vim.wo.wrap
  vim.notify('Line wrap: ' .. (vim.wo.wrap and 'ON' or 'OFF'))
end, { desc = '[T]oggle [L]ine wrap' })

vim.keymap.set('n', '<leader>td', function()
  local enabled = not vim.diagnostic.is_enabled()
  vim.diagnostic.enable(enabled)
  vim.notify('Diagnostics: ' .. (enabled and 'ON' or 'OFF'))
end, { desc = '[T]oggle [D]iagnostics' })

vim.keymap.set('n', '<leader>to', function()
  vim.o.scrolloff = vim.o.scrolloff == 0 and 4 or 0
  vim.notify('Scrolloff: ' .. vim.o.scrolloff)
end, { desc = '[T]oggle scroll[O]ff' })

-- [[ Diagnostics & Terminal ]]
vim.keymap.set('n', '<leader>cd', function() vim.diagnostic.open_float() end, { desc = '[C]ode [D]iagnostic float' })
vim.keymap.set('n', 'gl', function() vim.diagnostic.open_float() end, { desc = '[G]lance [L]ine diagnostic' })
vim.keymap.set('n', '<leader>cD', vim.diagnostic.setloclist, { desc = '[C]ode [D]iagnostics list' })

vim.keymap.set('n', ']e', function()
  vim.diagnostic.jump { count = vim.v.count1, severity = vim.diagnostic.severity.ERROR }
end, { desc = 'Next [E]rror' })
vim.keymap.set('n', '[e', function()
  vim.diagnostic.jump { count = -vim.v.count1, severity = vim.diagnostic.severity.ERROR }
end, { desc = 'Prev [E]rror' })
vim.keymap.set('n', ']w', function()
  vim.diagnostic.jump { count = vim.v.count1, severity = vim.diagnostic.severity.WARN }
end, { desc = 'Next [W]arning' })
vim.keymap.set('n', '[w', function()
  vim.diagnostic.jump { count = -vim.v.count1, severity = vim.diagnostic.severity.WARN }
end, { desc = 'Prev [W]arning' })

vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })
