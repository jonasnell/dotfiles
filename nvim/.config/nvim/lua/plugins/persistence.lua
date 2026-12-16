vim.pack.add { 'https://github.com/folke/persistence.nvim' }

local persistence = require('persistence')

persistence.setup {
  need = 1,
  branch = true,
}

local function load_session(opts)
  local loaded = false
  local id = vim.api.nvim_create_autocmd('User', {
    pattern = 'PersistenceLoadPre',
    once = true,
    callback = function() loaded = true end,
  })
  persistence.load(opts)
  pcall(vim.api.nvim_del_autocmd, id)
  if not loaded then vim.notify('No saved session found', vim.log.levels.INFO) end
end

vim.keymap.set('n', '<leader>Sr', function() load_session() end, { desc = '[S]ession [R]estore (cwd)' })
vim.keymap.set('n', '<leader>Sl', function() load_session { last = true } end, { desc = '[S]ession restore [L]ast' })
vim.keymap.set('n', '<leader>Ss', function() persistence.select() end, { desc = '[S]ession [S]elect' })
vim.keymap.set('n', '<leader>Sd', function() persistence.stop() end, { desc = '[S]ession [D]on\'t save' })
