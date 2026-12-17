vim.pack.add { 'https://github.com/MeanderingProgrammer/render-markdown.nvim' }

require('render-markdown').setup {
  completions = { blink = { enabled = true } },
  latex = { enabled = false }, -- Handled graphically by snacks.image
  heading = {
    sign = false,
    position = 'inline',
    icons = { '' },
    backgrounds = {},
  },
  bullet = {
    icons = { '•', '◦', '·' },
  },
}

-- Match Obsidian Monokai Pro Spectrum theme headings and muted bullets
local function set_markdown_hl()
  local headings = { '#fc618d', '#fd9353', '#fce566', '#7bd88f', '#5ad4e6', '#948ae3' }
  for i, color in ipairs(headings) do
    vim.api.nvim_set_hl(0, '@markup.heading.' .. i .. '.markdown', { fg = color, bold = true })
    vim.api.nvim_set_hl(0, 'RenderMarkdownH' .. i, { fg = color, bold = true })
  end
  vim.api.nvim_set_hl(0, 'RenderMarkdownBullet', { fg = '#69676c' })
end

set_markdown_hl()
vim.api.nvim_create_autocmd('ColorScheme', {
  group = vim.api.nvim_create_augroup('custom-markdown-hl', { clear = true }),
  callback = set_markdown_hl,
})

vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('user-markdown', { clear = true }),
  pattern = 'markdown',
  callback = function(ev)
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
    vim.opt_local.conceallevel = 2

    vim.keymap.set('n', '<leader>tm', '<cmd>RenderMarkdown toggle<CR>', {
      buf = ev.buf,
      desc = '[T]oggle [M]arkdown render',
    })
  end,
})

local function open_pdf_in_okular(path)
  if vim.fn.executable 'okular' ~= 1 then
    vim.notify('okular is not installed', vim.log.levels.ERROR)
    return
  end

  local abs = vim.fn.fnamemodify(path, ':p')
  vim.system({ 'okular', '--unique', abs }, { detach = true })
end

local function step_okular_page(method)
  if vim.fn.executable 'qdbus-qt6' ~= 1 then return end
  vim.system({ 'qdbus-qt6' }, { text = true }, function(res)
    if res.code ~= 0 or not res.stdout then return end
    local svc = res.stdout:match '(org%.kde%.okular%S*)'
    if svc then vim.system { 'qdbus-qt6', svc, '/okular', 'org.kde.okular.' .. method } end
  end)
end

local function pick_pdf()
  local buf_dir = vim.fn.expand '%:p:h'
  local search_dir = (buf_dir ~= '' and vim.fn.isdirectory(buf_dir) == 1) and buf_dir or vim.fn.getcwd()
  local res = vim.system({ 'rg', '--files', '-g', '*.pdf', search_dir }, { text = true }):wait()
  local files = {}
  if res.code == 0 and res.stdout then
    for line in res.stdout:gmatch '[^\r\n]+' do
      files[#files + 1] = line
    end
  end
  if #files == 0 and search_dir ~= vim.fn.getcwd() then
    res = vim.system({ 'rg', '--files', '-g', '*.pdf', vim.fn.getcwd() }, { text = true }):wait()
    if res.code == 0 and res.stdout then
      for line in res.stdout:gmatch '[^\r\n]+' do
        files[#files + 1] = line
      end
    end
  end

  if #files == 0 then
    vim.notify('No PDF files found in ' .. search_dir, vim.log.levels.INFO)
    return
  end
  if #files == 1 then
    open_pdf_in_okular(files[1])
    return
  end

  table.sort(files)
  vim.ui.select(files, {
    prompt = 'Open PDF in Okular:',
    format_item = function(item) return vim.fn.fnamemodify(item, ':.') end,
  }, function(choice)
    if choice then open_pdf_in_okular(choice) end
  end)
end

vim.api.nvim_create_autocmd('BufReadCmd', {
  group = vim.api.nvim_create_augroup('user-open-pdf', { clear = true }),
  pattern = { '*.pdf', '*.PDF' },
  callback = function(ev)
    local path = vim.api.nvim_buf_get_name(ev.buf)
    if path == '' then return end
    vim.bo[ev.buf].buflisted = false
    open_pdf_in_okular(path)
    vim.schedule(function()
      if not vim.api.nvim_buf_is_valid(ev.buf) then return end
      local ok, bufremove = pcall(require, 'mini.bufremove')
      if ok then
        bufremove.wipeout(ev.buf, true)
      else
        pcall(vim.api.nvim_buf_delete, ev.buf, { force = true })
      end
    end)
  end,
})

vim.api.nvim_create_user_command('Pdf', function(opts)
  if opts.args ~= '' then
    open_pdf_in_okular(opts.args)
  else
    pick_pdf()
  end
end, { nargs = '?', complete = 'file', desc = 'Open PDF in Okular' })

vim.keymap.set('n', '<leader>sp', pick_pdf, { desc = '[S]plit [P]DF (Okular)' })
vim.keymap.set({ 'n', 'i' }, '<M-j>', function() step_okular_page 'slotNextPage' end, { desc = 'Next PDF page (Okular)' })
vim.keymap.set({ 'n', 'i' }, '<M-k>', function() step_okular_page 'slotPreviousPage' end, { desc = 'Previous PDF page (Okular)' })
