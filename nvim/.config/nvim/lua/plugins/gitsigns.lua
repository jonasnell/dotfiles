vim.pack.add { 'https://github.com/lewis6991/gitsigns.nvim' }

local gitsigns = require('gitsigns')
local blame_fmt = require('gitsigns.blame_formatter')

local function format_blame_without_diag(fmt)
  return function(name, blame_info)
    local lnum = vim.api.nvim_win_get_cursor(0)[1] - 1
    if vim.diagnostic.is_enabled { bufnr = 0 } and #vim.diagnostic.get(0, { lnum = lnum }) > 0 then
      local ok, tiny_state = pcall(require, 'tiny-inline-diagnostic.state')
      if not ok or tiny_state.user_toggle_state then return {} end
    end
    return {
      {
        blame_fmt.expand_string(fmt, name, blame_info, { self_author_text = 'You' }),
        'GitSignsCurrentLineBlame',
      },
    }
  end
end

gitsigns.setup {
  current_line_blame = true,
  current_line_blame_opts = {
    virt_text = true,
    virt_text_pos = 'eol', -- Show at end of line like VS Code
    delay = 300,
    ignore_whitespace = false,
  },
  current_line_blame_formatter = format_blame_without_diag ' <author>, <author_time:%R> • <summary> (<abbrev_sha>)',
  current_line_blame_formatter_nc = format_blame_without_diag ' <author>',
  on_attach = function(bufnr)
    -- Navigation
    vim.keymap.set('n', ']c', function()
      if vim.wo.diff then
        vim.cmd.normal { ']c', bang = true }
      else
        gitsigns.nav_hunk 'next'
      end
    end, { desc = 'Jump to next git [c]hange', buf = bufnr })

    vim.keymap.set('n', '[c', function()
      if vim.wo.diff then
        vim.cmd.normal { '[c', bang = true }
      else
        gitsigns.nav_hunk 'prev'
      end
    end, { desc = 'Jump to previous git [c]hange', buf = bufnr })

    -- Visual mode actions
    vim.keymap.set('x', '<leader>gs', function() gitsigns.stage_hunk { vim.fn.line '.', vim.fn.line 'v' } end, { desc = 'Git [s]tage hunk', buf = bufnr })
    vim.keymap.set('x', '<leader>gr', function() gitsigns.reset_hunk { vim.fn.line '.', vim.fn.line 'v' } end, { desc = 'Git [r]eset hunk', buf = bufnr })

    -- Normal mode actions
    vim.keymap.set('n', '<leader>gs', gitsigns.stage_hunk, { desc = 'Git [s]tage hunk', buf = bufnr })
    vim.keymap.set('n', '<leader>gr', gitsigns.reset_hunk, { desc = 'Git [r]eset hunk', buf = bufnr })
    vim.keymap.set('n', '<leader>gS', gitsigns.stage_buffer, { desc = 'Git [S]tage buffer', buf = bufnr })
    vim.keymap.set('n', '<leader>gR', gitsigns.reset_buffer, { desc = 'Git [R]eset buffer', buf = bufnr })
    vim.keymap.set('n', '<leader>gp', gitsigns.preview_hunk, { desc = 'Git [p]review hunk', buf = bufnr })
    vim.keymap.set('n', '<leader>gi', gitsigns.preview_hunk_inline, { desc = 'Git preview hunk [i]nline', buf = bufnr })
    vim.keymap.set('n', '<leader>gb', function() gitsigns.blame_line { full = true } end, { desc = 'Git [b]lame line', buf = bufnr })
    vim.keymap.set('n', '<leader>gd', gitsigns.diffthis, { desc = 'Git [d]iff against index', buf = bufnr })
    vim.keymap.set('n', '<leader>gD', function() gitsigns.diffthis '~' end, { desc = 'Git [D]iff against last commit', buf = bufnr })
    vim.keymap.set('n', '<leader>gQ', function() gitsigns.setqflist 'all' end, { desc = 'Git hunk [Q]uickfix list (repo)', buf = bufnr })
    vim.keymap.set('n', '<leader>gq', gitsigns.setqflist, { desc = 'Git hunk [q]uickfix list (buffer)', buf = bufnr })

    -- Toggles
    vim.keymap.set('n', '<leader>tb', gitsigns.toggle_current_line_blame, { desc = '[T]oggle git show [b]lame line', buf = bufnr })
    vim.keymap.set('n', '<leader>tw', gitsigns.toggle_word_diff, { desc = '[T]oggle git intra-line [w]ord diff', buf = bufnr })

    -- Text object
    vim.keymap.set({ 'o', 'x' }, 'ih', gitsigns.select_hunk, { desc = 'Text object [i]nside [h]unk', buf = bufnr })
  end,
}
