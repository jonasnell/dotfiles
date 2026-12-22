vim.pack.add { 'https://github.com/MeanderingProgrammer/render-markdown.nvim' }

require('render-markdown').setup {
  render_modes = true,
  completions = { blink = { enabled = true } },
  latex = { enabled = true, block = false, highlight = 'RenderMarkdownMath' }, -- Block math handled by snacks.image
  heading = {
    sign = false,
    position = 'inline',
    icons = { '' },
    backgrounds = {},
  },
  bullet = {
    icons = { '•', '◦', '·' },
  },
  code = {
    sign = false,
    left_pad = 1,
    right_pad = 1,
    language_pad = 1,
    border = 'thin',
    inline_pad = 1,
  },
}

-- Match Obsidian theme colors
local function set_markdown_hl()
  local headings = { '#fc618d', '#fd9353', '#fce566', '#7bd88f', '#5ad4e6', '#948ae3' }
  for i, color in ipairs(headings) do
    vim.api.nvim_set_hl(0, '@markup.heading.' .. i .. '.markdown', { fg = color, bold = true })
    vim.api.nvim_set_hl(0, 'RenderMarkdownH' .. i, { fg = color, bold = true })
  end
  vim.api.nvim_set_hl(0, 'RenderMarkdownBullet', { fg = '#69676c' })
  vim.api.nvim_set_hl(0, 'RenderMarkdownMath', { fg = '#f7f1ff', italic = true })
  vim.api.nvim_set_hl(0, 'RenderMarkdownCode', { bg = '#202020' })
  vim.api.nvim_set_hl(0, 'RenderMarkdownCodeBorder', { bg = '#202020' })
  vim.api.nvim_set_hl(0, 'RenderMarkdownCodeInline', { bg = '#202020', fg = '#9e9ca1' })
  vim.api.nvim_set_hl(0, '@markup.raw.markdown_inline', { bg = '#202020', fg = '#9e9ca1' })
end

set_markdown_hl()
vim.api.nvim_create_autocmd('ColorScheme', {
  group = vim.api.nvim_create_augroup('custom-markdown-hl', { clear = true }),
  callback = set_markdown_hl,
})

local function paste_image_or_text()
  local fallback = function() vim.cmd 'normal! "+p' end
  if vim.fn.executable 'wl-paste' ~= 1 then return fallback() end

  local types_res = vim.system({ 'wl-paste', '--list-types' }, { text = true }):wait()
  if types_res.code ~= 0 or not types_res.stdout then return fallback() end
  if types_res.stdout:find('text/plain', 1, true) then return fallback() end

  local mime = types_res.stdout:match 'image/png' or types_res.stdout:match 'image/[%w%+%.%-]+'
  if not mime then return fallback() end

  local img_res = vim.system({ 'wl-paste', '--no-newline', '--type', mime }):wait()
  if img_res.code ~= 0 or not img_res.stdout or #img_res.stdout == 0 then return fallback() end

  local note_dir = vim.fn.expand '%:p:h'
  if note_dir == '' or vim.fn.isdirectory(note_dir) ~= 1 then note_dir = vim.fn.getcwd() end
  local note_name = vim.fn.expand '%:t:r'
  if note_name == '' then note_name = 'image' end

  local is_tex = vim.bo.filetype == 'tex' or vim.bo.filetype == 'plaintex'
  local subdir = is_tex and 'figures' or 'Bilder'
  local img_dir = note_dir .. '/' .. subdir
  vim.fn.mkdir(img_dir, 'p')

  local sec, usec = vim.uv.gettimeofday()
  local fname = string.format('%s-%d.png', note_name, sec * 1000 + math.floor(usec / 1000))
  local fpath = img_dir .. '/' .. fname

  if mime == 'image/png' then
    local f = io.open(fpath, 'wb')
    if not f then
      vim.notify('Failed to save image: ' .. fpath, vim.log.levels.ERROR)
      return
    end
    f:write(img_res.stdout)
    f:close()
  elseif vim.fn.executable 'magick' == 1 then
    local conv = vim.system({ 'magick', '-', fpath }, { stdin = img_res.stdout }):wait()
    if conv.code ~= 0 then
      vim.notify('Failed to convert clipboard image to PNG', vim.log.levels.ERROR)
      return
    end
  else
    return fallback()
  end

  if is_tex then
    local fig = {
      '\\begin{figure}[htbp]',
      '  \\centering',
      ('  \\includegraphics[width=0.8\\textwidth]{./%s/%s}'):format(subdir, fname),
      '  \\caption{}',
      '\\end{figure}',
    }
    vim.api.nvim_put(fig, 'l', true, true)
    return
  end

  local dims = ''
  if vim.fn.executable 'identify' == 1 then
    local id = vim.system({ 'identify', '-format', '%wx%h', fpath }, { text = true }):wait()
    if id.code == 0 and id.stdout then dims = vim.trim(id.stdout) end
  end

  local encoded = fname:gsub('[^%w%-_%.~]', function(c) return string.format('%%%02X', c:byte()) end)
  local alt = dims ~= '' and ('|' .. dims) or ''
  local link = string.format('![%s](./Bilder/%s)', alt, encoded)
  vim.api.nvim_put({ link }, 'c', true, true)
end

local function toggle_checkbox()
  local line = vim.api.nvim_get_current_line()
  local updated, n = line:gsub('^(%s*>?%s*[-*+]%s+)%[%s%]', '%1[x]', 1)
  if n == 0 then updated, n = line:gsub('^(%s*>?%s*[-*+]%s+)%[[xX]%]', '%1[ ]', 1) end
  if n == 0 then updated, n = line:gsub('^(%s*>?%s*[-*+]%s+)', '%1[ ] ', 1) end
  if n > 0 then vim.api.nvim_set_current_line(updated) end
end

-- [[ Lists & quotes ]]
local function list_prefix(line, increment)
  local quote, rest = line:match '^(%s*>%s*)(.*)$'
  quote = quote or ''
  local body = quote ~= '' and rest or line

  local indent, bullet = body:match '^(%s*)([-*+])%s+%[[ xX]%]%s*'
  if bullet then return quote .. indent .. bullet .. ' [ ] ', body:match '^%s*[-*+]%s+%[[ xX]%]%s*$' ~= nil end

  indent, bullet = body:match '^(%s*)([-*+])%s+'
  if bullet then return quote .. indent .. bullet .. ' ', body:match '^%s*[-*+]%s*$' ~= nil end

  local num, sep
  indent, num, sep = body:match '^(%s*)(%d+)([%.%)])%s+'
  if num then
    local next_num = increment and (tonumber(num) + 1) or tonumber(num)
    return quote .. indent .. next_num .. sep .. ' ', body:match '^%s*%d+[%.%)]%s*$' ~= nil
  end

  if quote ~= '' then
    local q = quote:gsub('%s+$', '') .. ' '
    return q, rest:match '^%s*$' ~= nil
  end
  return nil, false
end

local function open_markdown_line(above)
  local prefix = list_prefix(vim.api.nvim_get_current_line(), not above)
  local cmd = above and 'O' or 'o'
  if not prefix then return cmd end
  return cmd .. '<Cmd>call setline(".", "")<CR>' .. prefix
end

local function markdown_cr()
  local line = vim.api.nvim_get_current_line()
  local col = vim.api.nvim_win_get_cursor(0)[2]
  local prefix, is_empty = list_prefix(line, true)
  if prefix and col >= #line:gsub('%s+$', '') then
    local keys = is_empty and '<Cmd>call setline(".", "")<CR>' or ('<CR><Cmd>call setline(".", "")<CR>' .. prefix)
    return vim.api.nvim_replace_termcodes(keys, true, false, true)
  end
  local ok, npairs = pcall(require, 'nvim-autopairs')
  if ok then return npairs.autopairs_cr() end
  return vim.api.nvim_replace_termcodes('<CR>', true, false, true)
end

function _G.user_markdown_foldexpr(lnum)
  local line = vim.fn.getline(lnum)
  if line:match '^%s*>%s*%[![^%]]+%]' then return '>1' end
  if line:match '^%s*>' then return '=' end
  return '0'
end

vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('user-markdown', { clear = true }),
  pattern = 'markdown',
  callback = function(ev)
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
    vim.opt_local.spell = true
    vim.opt_local.conceallevel = 2
    vim.opt_local.foldmethod = 'expr'
    vim.opt_local.foldexpr = 'v:lua.user_markdown_foldexpr(v:lnum)'
    vim.opt_local.foldtext = ''
    vim.opt_local.foldlevel = 99
    vim.opt_local.fillchars:append 'fold: '

    -- Collapse `> [!type]-` callouts on open
    vim.schedule(function()
      if not vim.api.nvim_buf_is_valid(ev.buf) then return end
      vim.api.nvim_buf_call(ev.buf, function()
        for lnum, line in ipairs(vim.api.nvim_buf_get_lines(ev.buf, 0, -1, false)) do
          if line:match '^%s*>%s*%[![^%]]+%]%-' then
            pcall(vim.api.nvim_command, lnum .. 'foldclose')
          end
        end
      end)
    end)

    vim.keymap.set('n', '<leader>tr', function()
      local rmd = require('render-markdown')
      local enable = not rmd.get(ev.buf)
      rmd.set_buf(enable)
      vim.wo.conceallevel = enable and 2 or 0
      vim.notify('Markdown render: ' .. (enable and 'ON' or 'OFF'))
    end, { buf = ev.buf, desc = '[T]oggle [R]ender' })

    vim.keymap.set('n', '<leader>tc', toggle_checkbox, { buf = ev.buf, desc = '[T]oggle [C]heckbox' })

    vim.keymap.set('n', '<leader>p', paste_image_or_text, {
      buf = ev.buf,
      desc = 'Paste from clipboard (image -> ./Bilder)',
    })

    vim.keymap.set('n', 'o', function() return open_markdown_line(false) end, {
      buf = ev.buf,
      expr = true,
      desc = 'Open line below (continue Markdown list/quote)',
    })
    vim.keymap.set('n', 'O', function() return open_markdown_line(true) end, {
      buf = ev.buf,
      expr = true,
      desc = 'Open line above (continue Markdown list/quote)',
    })
    vim.keymap.set('i', '<CR>', markdown_cr, {
      buf = ev.buf,
      expr = true,
      replace_keycodes = false,
      desc = 'Continue Markdown list/quote or exit empty item',
    })
    vim.keymap.set('i', '<Tab>', function()
      local line = vim.api.nvim_get_current_line()
      if line:match '^%s*[-*+]%s' or line:match '^%s*%d+[%.%)]%s' then return '<C-t>' end
      return '<Tab>'
    end, { buf = ev.buf, expr = true, desc = 'Indent Markdown list item' })
  end,
})

-- [[ Okular PDF ]]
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

-- [[ Vault sync ]]
local VAULT_DIR = vim.fn.expand '~/Vault'
local vault_pulled = false
local vault_dirty = false
local vault_timer = nil

local function in_vault(buf)
  local name = vim.api.nvim_buf_get_name(buf)
  return name ~= '' and vim.startswith(vim.fn.fnamemodify(name, ':p'), VAULT_DIR .. '/')
end

local function stop_vault_timer()
  if not vault_timer then return end
  vault_timer:stop()
  vault_timer:close()
  vault_timer = nil
end

local function run_vault_sync(action, silent_exit, on_done)
  if vim.fn.executable 'vault-sync' ~= 1 then return end
  local cmd = action == 'pull' and { 'vault-sync', 'pull' } or { 'vault-sync' }
  if silent_exit then
    vim.system(cmd, { detach = true })
    return
  end
  vim.system(cmd, { text = true, detach = action == 'sync' }, function(res)
    vim.schedule(function()
      if res.code ~= 0 then
        local msg = vim.trim((res.stderr or '') ~= '' and res.stderr or (res.stdout or 'unknown error'))
        vim.notify('Vault ' .. action .. ' failed: ' .. msg, vim.log.levels.ERROR)
      elseif on_done then
        on_done()
      end
    end)
  end)
end

local vault_group = vim.api.nvim_create_augroup('user-vault-sync', { clear = true })

vim.api.nvim_create_autocmd('BufReadPost', {
  group = vault_group,
  callback = function(ev)
    if vault_pulled or not in_vault(ev.buf) then return end
    vault_pulled = true
    run_vault_sync('pull', false, function()
      vim.cmd 'silent! checktime'
      vim.notify 'Vault pulled'
    end)
  end,
})

vim.api.nvim_create_autocmd('BufWritePost', {
  group = vault_group,
  callback = function(ev)
    if not in_vault(ev.buf) then return end
    vault_dirty = true
    stop_vault_timer()
    vault_timer = assert(vim.uv.new_timer())
    vault_timer:start(3 * 60 * 1000, 0, function()
      stop_vault_timer()
      vim.schedule(function()
        vault_dirty = false
        run_vault_sync('sync', false, function() vim.notify 'Vault synced' end)
      end)
    end)
  end,
})

vim.api.nvim_create_autocmd('VimLeavePre', {
  group = vault_group,
  callback = function()
    stop_vault_timer()
    if vault_dirty then
      vault_dirty = false
      run_vault_sync('sync', true)
    end
  end,
})

vim.api.nvim_create_user_command('VaultSync', function()
  stop_vault_timer()
  vault_dirty = false
  run_vault_sync('sync', false, function() vim.notify 'Vault synced' end)
end, { desc = 'Commit, pull, and push ~/Vault' })

return { paste_image_or_text = paste_image_or_text }
