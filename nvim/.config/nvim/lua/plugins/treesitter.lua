vim.pack.add {
  { src = 'https://github.com/nvim-treesitter/nvim-treesitter', version = 'main' },
  { src = 'https://github.com/nvim-treesitter/nvim-treesitter-textobjects', version = 'main' },
}

local ts = require('nvim-treesitter')

local parsers = {
  'bash',
  'bibtex',
  'c',
  'diff',
  'html',
  'latex',
  'lua',
  'luadoc',
  'markdown',
  'markdown_inline',
  'python',
  'query',
  'rust',
  'toml',
  'vim',
  'vimdoc',
}
ts.install(parsers)

local function attach(buf, lang)
  if not vim.api.nvim_buf_is_valid(buf) then return end
  if not vim.treesitter.language.add(lang) then return end

  vim.treesitter.start(buf, lang)

  if vim.treesitter.query.get(lang, 'indents') ~= nil then
    vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end
end

local available = ts.get_available()

vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('custom-treesitter', { clear = true }),
  callback = function(ev)
    -- Let VimTeX handle .tex syntax/indent so vimtex#syntax#in_mathzone() works
    if ev.match == 'tex' or ev.match == 'plaintex' then return end
    local buf = ev.buf
    local lang = vim.treesitter.language.get_lang(ev.match)
    if not lang then return end

    if vim.tbl_contains(ts.get_installed 'parsers', lang) then
      attach(buf, lang)
    elseif vim.tbl_contains(available, lang) then
      ts.install(lang):await(function() attach(buf, lang) end)
    else
      attach(buf, lang)
    end
  end,
})

require('nvim-treesitter-textobjects').setup {
  move = { set_jumps = true },
}

local ts_move = require('nvim-treesitter-textobjects.move')
vim.keymap.set({ 'n', 'x', 'o' }, ']f', function() ts_move.goto_next_start('@function.outer', 'textobjects') end, { desc = 'Next [F]unction start' })
vim.keymap.set({ 'n', 'x', 'o' }, '[f', function() ts_move.goto_previous_start('@function.outer', 'textobjects') end, { desc = 'Prev [F]unction start' })
vim.keymap.set({ 'n', 'x', 'o' }, ']F', function() ts_move.goto_next_end('@function.outer', 'textobjects') end, { desc = 'Next [F]unction end' })
vim.keymap.set({ 'n', 'x', 'o' }, '[F', function() ts_move.goto_previous_end('@function.outer', 'textobjects') end, { desc = 'Prev [F]unction end' })
