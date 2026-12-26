local ls = require('luasnip')
local s = ls.snippet
local sn = ls.snippet_node
local t = ls.text_node
local i = ls.insert_node
local f = ls.function_node
local d = ls.dynamic_node
local rep = require('luasnip.extras').rep
local events = require('luasnip.util.events')
local fmta = require('luasnip.extras.fmt').fmta

local latex = require('plugins.latex')
local in_math = latex.in_math
local in_display = latex.in_display_math
local in_text = latex.in_text

local function is_tex_buf()
  local ft = vim.bo.filetype
  return ft == 'tex' or ft == 'plaintex'
end

local function in_tex_text() return is_tex_buf() and in_text() end

local show_blink = {
  [1] = {
    [events.enter] = function()
      if not is_tex_buf() then return end
      local ok, blink = pcall(require, 'blink.cmp')
      if ok then blink.show { providers = { 'lsp' } } end
    end,
  },
}

local GREEK = table.concat({
  'alpha', 'beta', 'gamma', 'Gamma', 'delta', 'Delta', 'varepsilon', 'epsilon',
  'zeta', 'eta', 'vartheta', 'theta', 'Theta', 'iota', 'kappa', 'lambda', 'Lambda',
  'mu', 'nu', 'xi', 'Xi', 'omicron', 'pi', 'Pi', 'varrho', 'rho', 'varsigma',
  'sigma', 'Sigma', 'tau', 'upsilon', 'Upsilon', 'varphi', 'phi', 'Phi', 'chi',
  'psi', 'Psi', 'omega', 'Omega',
}, '|')

local FUNC = table.concat({
  'arcsin', 'arccos', 'arctan', 'sinh', 'cosh', 'tanh', 'sin', 'cos', 'tan',
  'sec', 'csc', 'cot', 'log', 'ln', 'min', 'max', 'sup', 'inf', 'det', 'dim',
  'ker', 'deg', 'hom', 'gcd', 'mod',
}, '|')

local SYMBOL = table.concat({
  'forall', 'exists', 'infty', 'perp', 'parallel', 'mid', 'subseteq', 'subset',
  'supseteq', 'supset', 'cup', 'cap', 'setminus', 'times', 'otimes', 'oplus',
  'approx', 'equiv', 'propto', 'simeq', 'sim', 'cong', 'nabla', 'partial', 'ell',
  'wp', 'Re', 'Im', 'to', 'gets', 'implies', 'impliedby', 'leftrightarrow', 'iff',
  'mapsto', 'in', 'cdot', 'cdots', 'vdots', 'ddots', 'dots', 'leq', 'geq', 'neq',
}, '|')

local ATOM = ('(\\\\(?:%s|ell|nabla|partial)|(?<![\\\\a-zA-Z])[a-zA-Z])'):format(GREEK)
local OVERSET_ATOM = ('(\\\\(?:%s|%s)|[=<>~+\\-*]|(?<![\\\\a-zA-Z])[a-zA-Z])'):format(GREEK, SYMBOL)

local function cap(idx)
  return f(function(_, snip) return snip.captures[idx] or '' end)
end

local function visual_or_insert(_, parent)
  local sel = parent.snippet.env.LS_SELECT_RAW
  if sel and #sel > 0 then return sn(nil, { t(sel) }) end
  return sn(nil, { i(1) })
end

-- Detect $$ typed inside $|$
local function in_empty_inline_for_display()
  local pos = vim.api.nvim_win_get_cursor(0)
  local line = vim.api.nvim_get_current_line()
  return line:sub(pos[2] + 1, pos[2] + 1) == '$' and latex.math_zone(2) == nil
end

local manual = {
  -- Math mode
  s({ trig = 'mk', wordTrig = true }, fmta('$<>$<>', { i(1), i(0) }), { condition = in_text }),
  s({ trig = 'dm', wordTrig = true }, fmta('$$\n<>\n$$<>', { i(1), i(0) }), { condition = in_text }),

  -- Environments
  s(
    { trig = '(?<![\\\\a-zA-Z])(cases|align|aligned|gather|gathered|split|[pbvBV]?matrix)', trigEngine = 'ecma', wordTrig = false },
    fmta('\\begin{<>}\n<>\n\\end{<>}', { cap(1), i(0), cap(1) }),
    { condition = in_math }
  ),
  s(
    { trig = 'array', wordTrig = true },
    fmta('\\begin{array}{<>}\n<>\n\\end{array}', { i(1, 'l'), i(0) }),
    { condition = in_math }
  ),
  s(
    { trig = 'beg', wordTrig = true },
    fmta('\\begin{<>}\n<>\n\\end{<>}', { i(1), i(0), rep(1) }),
    { condition = function() return in_math() or is_tex_buf() end, callbacks = show_blink }
  ),

  -- References & citations
  s({ trig = 'ref', wordTrig = true }, fmta('\\ref{<>}<>', { i(1), i(0) }), { condition = in_tex_text, callbacks = show_blink }),
  s({ trig = 'eqref', wordTrig = true }, fmta('\\eqref{<>}<>', { i(1), i(0) }), { condition = in_tex_text, callbacks = show_blink }),
  s({ trig = 'cite', wordTrig = true }, fmta('\\cite{<>}<>', { i(1), i(0) }), { condition = in_tex_text, callbacks = show_blink }),

  -- Common math constructs
  s({ trig = 'sum', wordTrig = true }, fmta('\\sum_{<>=<>}^{<>} <>', { i(1, 'i'), i(2, '1'), i(3, 'n'), i(0) }), { condition = in_math }),
  s({ trig = 'prod', wordTrig = true }, fmta('\\prod_{<>=<>}^{<>} <>', { i(1, 'i'), i(2, '1'), i(3, 'n'), i(0) }), { condition = in_math }),
  s({ trig = 'int', wordTrig = true }, fmta('\\int_{<>}^{<>} <>', { i(1, '-\\infty'), i(2, '\\infty'), i(0) }), { condition = in_math }),
  s({ trig = 'lim', wordTrig = true }, fmta('\\lim_{<> \\to <>} <>', { i(1, 'n'), i(2, '\\infty'), i(0) }), { condition = in_math }),
  s({ trig = 'sq', wordTrig = true }, fmta('\\sqrt{<>}<>', { i(1), i(0) }), { condition = in_math }),
  s({ trig = 'len', wordTrig = true }, fmta('|<>|<>', { i(1), i(0) }), { condition = in_math }),
  s({ trig = 'abs', wordTrig = true }, fmta('\\left|<>\\right|<>', { i(1), i(0) }), { condition = in_math }),
  s({ trig = 'norm', wordTrig = true }, fmta('\\left\\|<>\\right\\|<>', { i(1), i(0) }), { condition = in_math }),

  -- Auto-backslash commands
  s(
    { trig = '(?<![\\\\a-zA-Z])(' .. FUNC .. '|' .. SYMBOL .. ')', trigEngine = 'ecma', wordTrig = false, priority = 1100 },
    { t '\\', cap(1) },
    { condition = in_math }
  ),
  s(
    {
      trig = '(?<![\\\\a-zA-Z])(mathrm|mathcal|mathbb|mathbf|mathit|mathsf|mathtt|textbf|textit|texttt|textrm|operatorname|sqrt|overline|underline|widehat|widetilde|overbrace|underbrace)',
      trigEngine = 'ecma',
      wordTrig = false,
      priority = 1100,
    },
    fmta('\\<>{<>}<>', { cap(1), i(1), i(0) }),
    { condition = in_math }
  ),

  -- Shorthands
  s({ trig = 'xor', wordTrig = true }, t '\\oplus', { condition = in_math }),
  s({ trig = 'notin', wordTrig = true }, t '\\notin', { condition = in_math }),
  s({ trig = '.', wordTrig = true }, t '\\cdot', { condition = in_math }),
  s({ trig = 'empt', wordTrig = true }, t '\\varnothing', { condition = in_math }),
  s({ trig = 'fa', wordTrig = true }, t '\\forall', { condition = in_math }),
  s({ trig = 'ex', wordTrig = true }, t '\\exists', { condition = in_math }),
  s({ trig = 'qd', wordTrig = true }, t '\\quad', { condition = in_math }),
  s({ trig = 'qq', wordTrig = true }, t '\\qquad', { condition = in_math }),
  s({ trig = 'qed', wordTrig = true }, t '\\tag*{$\\square$}', { condition = in_display }),

  -- Math text styling
  s({ trig = 'mc', wordTrig = true }, fmta('\\mathcal{<>}<>', { i(1), i(0) }), { condition = in_math }),
  s({ trig = 'bb', wordTrig = true }, fmta('\\mathbb{<>}<>', { i(1), i(0) }), { condition = in_math }),
  s({ trig = 'bf', wordTrig = true }, fmta('\\mathbf{<>}<>', { i(1), i(0) }), { condition = in_math }),
  s({ trig = 'rm', wordTrig = true }, fmta('\\mathrm{<>}<>', { i(1), i(0) }), { condition = in_math }),
  s({ trig = 'it', wordTrig = true }, fmta('\\mathit{<>}<>', { i(1), i(0) }), { condition = in_math }),
  s({ trig = 'tt', wordTrig = true }, fmta('\\mathtt{<>}<>', { i(1), i(0) }), { condition = in_math }),
  s({ trig = '(?<![\\\\a-zA-Z])mc([a-zA-Z]+)', trigEngine = 'ecma', wordTrig = false }, fmta('\\mathcal{<>}', { cap(1) }), { condition = in_math }),
  s({ trig = '(?<![\\\\a-zA-Z])bb([a-zA-Z]+)', trigEngine = 'ecma', wordTrig = false }, fmta('\\mathbb{<>}', { cap(1) }), { condition = in_math }),
  s({ trig = 'set', wordTrig = true }, fmta('\\{<>\\}<>', { i(1), i(0) }), { condition = in_math }),
  s({ trig = '(?<![\\\\a-zA-Z])set([a-zA-Z0-9,_]+)', trigEngine = 'ecma', wordTrig = false }, fmta('\\{<>\\}', { cap(1) }), { condition = in_math }),

  -- Relations & arrows
  s({ trig = '==', wordTrig = false }, t '\\equiv', { condition = in_math }),
  s({ trig = '!=', wordTrig = false }, t '\\neq', { condition = in_math }),
  s({ trig = '>=', wordTrig = false }, t '\\geq', { condition = in_math }),
  s({ trig = '<=', wordTrig = false }, t '\\leq', { condition = in_math }),
  s({ trig = '>>', wordTrig = false }, t '\\gg', { condition = in_math }),
  s({ trig = '<<', wordTrig = false }, t '\\ll', { condition = in_math }),
  s({ trig = '<->', wordTrig = false }, t '\\leftrightarrow', { condition = in_math }),
  s({ trig = '->', wordTrig = false }, t '\\to', { condition = in_math }),
  s({ trig = '<-', wordTrig = false }, t '\\gets', { condition = in_math }),
  s({ trig = '!>', wordTrig = false }, t '\\mapsto', { condition = in_math }),
  s({ trig = '<=>', wordTrig = false }, t '\\iff', { condition = in_math }),
  s({ trig = '=>', wordTrig = false }, t '\\implies', { condition = in_math }),
  s({ trig = '=<', wordTrig = false }, t '\\impliedby', { condition = in_math }),
  s({ trig = 'xl', wordTrig = true }, fmta('\\xleftarrow{<>}<>', { i(1), i(0) }), { condition = in_math }),
  s({ trig = 'xr', wordTrig = true }, fmta('\\xrightarrow{<>}<>', { i(1), i(0) }), { condition = in_math }),

  -- Operations & scripts
  s({ trig = 'sr', wordTrig = false }, t '^{2}', { condition = in_math }),
  s({ trig = 'cb', wordTrig = false }, t '^{3}', { condition = in_math }),
  s({ trig = 'ss', wordTrig = true }, fmta('_{<>}^{<>}<>', { i(1), i(2), i(0) }), { condition = in_math }),

  -- Accents & postfixes
  s(
    { trig = '(?<![\\\\a-zA-Z])(hat|bar|ddot|dot|tilde|vec)', trigEngine = 'ecma', wordTrig = false },
    fmta('\\<>{<>}<>', { cap(1), i(1), i(0) }),
    { condition = in_math }
  ),
  s(
    { trig = ATOM .. '(ddot|dot|hat|bar|tilde|vec)', trigEngine = 'ecma', wordTrig = false },
    fmta('\\<>{<>}', { cap(2), cap(1) }),
    { condition = in_math }
  ),
  s({ trig = 'und', wordTrig = true }, fmta('\\underline{<>}<>', { i(1), i(0) }), { condition = in_math }),
  s({ trig = ATOM .. 'und', trigEngine = 'ecma', wordTrig = false }, fmta('\\underline{<>}', { cap(1) }), { condition = in_math }),
  s({ trig = ATOM .. '\\*', trigEngine = 'ecma', wordTrig = false }, fmta('<>^*', { cap(1) }), { condition = in_math }),
  s({ trig = 'inv', wordTrig = true }, t '^{-1}', { condition = in_math }),
  s({ trig = ATOM .. 'inv', trigEngine = 'ecma', wordTrig = false }, fmta('<>^{-1}', { cap(1) }), { condition = in_math }),
  s({ trig = 'T', wordTrig = true, priority = 900 }, t '^{\\top}', { condition = in_math }),
  s({ trig = ATOM .. 'T', trigEngine = 'ecma', wordTrig = false }, fmta('<>^{\\top}', { cap(1) }), { condition = in_math }),
  s({ trig = 'os', wordTrig = true, priority = 900 }, fmta('\\overset{<>}{<>}<>', { i(1), i(2), i(0) }), { condition = in_math }),
  s(
    { trig = OVERSET_ATOM .. 'os', trigEngine = 'ecma', wordTrig = false },
    fmta('\\overset{<>}{<>}<>', { i(1), cap(1), i(0) }),
    { condition = in_math }
  ),
}

local autos = {
  -- Math mode entry
  s({ trig = '(^|\\s)\\$', trigEngine = 'ecma', wordTrig = false }, fmta('<>$<>$<>', { cap(1), i(1), i(0) }), { condition = in_text }),
  s({ trig = '$$', wordTrig = false, priority = 1500 }, fmta('$$\n<>\n$', { i(0) }), { condition = in_empty_inline_for_display }),

  -- Fractions
  s({ trig = '//', wordTrig = false, priority = 1500 }, fmta('\\frac{<>}{<>}<>', { d(1, visual_or_insert), i(2), i(0) }), { condition = in_math }),
  s(
    { trig = '((\\d*\\\\?[A-Za-z]+|\\d+)(?:[\\^_](?:\\{[^{}]+\\}|[A-Za-z0-9]))*)/', trigEngine = 'ecma', wordTrig = false },
    fmta('\\frac{<>}{<>}<>', { cap(1), i(1), i(0) }),
    { condition = in_math }
  ),

  -- Styling & symbols
  s({ trig = '"', wordTrig = false }, fmta('\\text{<>}<>', { i(1), i(0) }), { condition = in_math }),
  s({ trig = '~~', wordTrig = false }, t '\\approx', { condition = in_math }),
  s({ trig = '...', wordTrig = false }, t '\\dots', { condition = in_math }),
  s({ trig = '**', wordTrig = false }, t '\\cdot', { condition = in_math }),
  s({ trig = '^^', wordTrig = false }, fmta('^{<>}<>', { i(1), i(0) }), { condition = in_math }),
  s({ trig = '__', wordTrig = false }, fmta('_{<>}<>', { i(1), i(0) }), { condition = in_math }),

  -- Brackets
  s({ trig = '\\{', wordTrig = false, priority = 1100 }, fmta('\\{<>\\}<>', { i(1), i(0) }), { condition = in_math }),
  s({ trig = '(', wordTrig = false }, fmta('(<>)<>', { d(1, visual_or_insert), i(0) }), { condition = in_math }),
  s({ trig = '[', wordTrig = false }, fmta('[<>]<>', { d(1, visual_or_insert), i(0) }), { condition = in_math }),
  s({ trig = '{', wordTrig = false }, fmta('{<>}<>', { d(1, visual_or_insert), i(0) }), { condition = in_math }),
}

-- Greek letters
local greek_map = {
  [';a'] = '\\alpha',
  [';b'] = '\\beta',
  [';g'] = '\\gamma',
  [';G'] = '\\Gamma',
  [';d'] = '\\delta',
  [';D'] = '\\Delta',
  [';e'] = '\\varepsilon',
  [':e'] = '\\epsilon',
  [';z'] = '\\zeta',
  [';h'] = '\\eta',
  [';q'] = '\\theta',
  [';Q'] = '\\Theta',
  [':q'] = '\\vartheta',
  [':h'] = '\\vartheta',
  [';i'] = '\\iota',
  [';k'] = '\\kappa',
  [';l'] = '\\lambda',
  [';L'] = '\\Lambda',
  [';m'] = '\\mu',
  [';n'] = '\\nu',
  [';x'] = '\\xi',
  [';X'] = '\\Xi',
  [';p'] = '\\pi',
  [';P'] = '\\Pi',
  [';r'] = '\\rho',
  [':r'] = '\\varrho',
  [';s'] = '\\sigma',
  [';S'] = '\\Sigma',
  [':s'] = '\\varsigma',
  [';t'] = '\\tau',
  [';u'] = '\\upsilon',
  [';U'] = '\\Upsilon',
  [';f'] = '\\varphi',
  [';F'] = '\\Phi',
  [':f'] = '\\phi',
  [';c'] = '\\chi',
  [';y'] = '\\psi',
  [';Y'] = '\\Psi',
  [';o'] = '\\omega',
  [';O'] = '\\Omega',
}

for trig, repl in pairs(greek_map) do
  autos[#autos + 1] = s({ trig = trig, wordTrig = false }, t(repl), { condition = in_math })
end

for _, snip in ipairs(manual) do
  snip.hidden = true
end

return manual, autos
