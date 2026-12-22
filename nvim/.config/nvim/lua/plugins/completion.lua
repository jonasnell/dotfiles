vim.pack.add {
  { src = 'https://github.com/L3MON4D3/LuaSnip', version = vim.version.range '2.*' },
  { src = 'https://github.com/saghen/blink.cmp', version = vim.version.range '1.*' },
}

local luasnip = require('luasnip')
luasnip.setup {
  enable_autosnippets = true,
  store_selection_keys = '<Tab>',
  update_events = 'TextChanged,TextChangedI',
  region_check_events = 'CursorMoved,InsertEnter',
  delete_check_events = 'TextChanged,InsertLeave',
}
luasnip.filetype_extend('markdown', { 'tex' })
require('luasnip.loaders.from_lua').lazy_load {
  paths = vim.fn.stdpath 'config' .. '/lua/snippets',
}

local prose_filetypes = { markdown = true, tex = true, plaintex = true, text = true }

local function in_comment_or_string()
  local pos = vim.api.nvim_win_get_cursor(0)
  local ok, node = pcall(vim.treesitter.get_node, { pos = { pos[1] - 1, math.max(0, pos[2] - 1) } })
  if not ok or not node then return false end
  local t = node:type()
  return t:find 'comment' ~= nil or t:find 'string' ~= nil
end

require('blink.cmp').setup {
  keymap = {
    preset = 'enter',
    ['<C-space>'] = false, -- Free up for tmux prefix
    ['<C-n>'] = { 'show', 'select_next', 'fallback' },
    ['<C-p>'] = { 'show', 'select_prev', 'fallback' },
    ['<Tab>'] = {
      function(cmp)
        if luasnip.expand_or_locally_jumpable() then
          cmp.hide()
          vim.schedule(function() luasnip.expand_or_jump() end)
          return true
        end
      end,
      'fallback',
    },
    ['<S-Tab>'] = {
      function()
        if luasnip.locally_jumpable(-1) then
          vim.schedule(function() luasnip.jump(-1) end)
          return true
        end
      end,
      'fallback',
    },
  },
  appearance = { nerd_font_variant = 'mono' },
  completion = {
    menu = {
      auto_show = function(ctx, items)
        if ctx.trigger.kind == 'trigger_character' then return true end
        if not in_comment_or_string() then return true end
        for _, item in ipairs(items) do
          if item.source_id == 'path' then return true end
        end
        return false
      end,
    },
    ghost_text = { enabled = true, show_without_menu = false },
    documentation = { auto_show = true, auto_show_delay_ms = 200 },
  },
  sources = {
    default = { 'lsp', 'path', 'snippets', 'lazydev' },
    providers = {
      lazydev = { module = 'lazydev.integrations.blink', score_offset = 100 },
      lsp = {
        should_show_items = function(ctx)
          if vim.bo.filetype ~= 'markdown' then return true end
          local before = ctx.line:sub(1, ctx.cursor[2])
          return before:find '%[%[[^%]]*$' ~= nil or before:find '%]%([^%)]*$' ~= nil or before:find '%]%[[^%]]*$' ~= nil
        end,
      },
      snippets = { opts = { show_autosnippets = false } },
    },
  },
  snippets = { preset = 'luasnip' },
  fuzzy = { implementation = 'prefer_rust_with_warning' },
  signature = { enabled = true },
}

vim.api.nvim_create_autocmd('InsertEnter', {
  group = vim.api.nvim_create_augroup('blink-prose-docs', { clear = true }),
  callback = function()
    require('blink.cmp.config').completion.documentation.auto_show = not prose_filetypes[vim.bo.filetype]
  end,
})
