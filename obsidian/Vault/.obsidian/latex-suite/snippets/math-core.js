export default [
    // -------------------------
    // Environments / blocks
    // -------------------------
    // Inline / single-line environments
    {trigger: "cases", replacement: "\\begin{cases}\n$0\n\\end{cases}", options: "m"},

    // Multi-line environments (align, gather, matrix variants, etc.)
    {
        trigger: "\\b(align|aligned|gather|gathered|split|[pbvBV]?matrix)\\b",
        replacement: "\\begin{[[0]]}\n$0\n\\end{[[0]]}",
        options: "rm"
    },
    {trigger: "array", replacement: "\\begin{array}{${0:l}}\n$1\n\\end{array}", options: "m"},
    {trigger: "beg", replacement: "\\begin{$0}\n$1\n\\end{$0}", options: "m"},

    // -------------------------
    // Common math constructs
    // -------------------------
    {trigger: "\\b(sum|prod)\\b", replacement: "\\[[0]]_{${0:i}=${1:1}}^{${2:n}} $3", options: "rm"},
    {trigger: "int", replacement: "\\int_{${0:-\\infty}}^{${1:\\infty}} $2", options: "mw"},
    {trigger: "lim", replacement: "\\lim_{${0:n} \\to ${1:\\infty}} $2", options: "mw"},
    {trigger: "sq", replacement: "\\sqrt{$0}$1", options: "mw"},
    {trigger: "len", replacement: "|$0|$1", options: "mw"},
    {trigger: "abs", replacement: "\\left|$0\\right|$1", options: "mw"},
    {trigger: "norm", replacement: "\\left\\|$0\\right\\|$1", options: "mw"},
    // Empty fraction: // -> \frac{ numerator }{ denominator }
    {trigger: "//", replacement: "\\frac{$0}{$1}", options: "mA", priority: 10},
    // Term fraction: x// -> \frac{x}{ denominator }
    {trigger: /((\d+)|(\d*)(\\)?([A-Za-z]+)((\^|_)(\{\d+\}|\d))*)\//, replacement: "\\frac{[[0]]}{$0}", options: "rmA"},

    // -------------------------
    // Math text styling (shorthands + postfix)
    // -------------------------
    {trigger: "\"", replacement: "\\text{$0}$1", options: "mA"},
    {trigger: "mc", replacement: "\\mathcal{$0}$1", options: "mw"},
    {trigger: "bb", replacement: "\\mathbb{$0}$1", options: "mw"},
    {trigger: "bf", replacement: "\\mathbf{$0}$1", options: "mw"},
    {trigger: "rm", replacement: "\\mathrm{$0}$1", options: "mw"},
    {trigger: "it", replacement: "\\mathit{$0}$1", options: "mw"},
    {trigger: "tt", replacement: "\\mathtt{$0}$1", options: "mw"},
    {trigger: /\b(mc|bb)([a-zA-Z]+)/, replacement: (m) => `\\math${m[1] === 'mc' ? 'cal' : 'bb'}{${m[2]}}`, options: "rm", priority: 2},
    {trigger: "set", replacement: "\\{$0\\}$1", options: "mw"},
    {trigger: /\bset([a-zA-Z0-9,_]+)/, replacement: "\\{[[0]]\\}", options: "rm", priority: 2},

    // -------------------------
    // Basic operations / superscripts / subscripts
    // -------------------------
    {trigger: "**", replacement: "\\cdot", options: "mA"},
    {trigger: "sr", replacement: "^{2}", options: "m"},
    {trigger: "cb", replacement: "^{3}", options: "m"},
    {trigger: "^^", replacement: "^{$0}$1", options: "mA"},
    {trigger: "__", replacement: "_{$0}$1", options: "mA"},
    {trigger: "ss", replacement: "_{$0}^{$1}$2", options: "mw"},

    // -------------------------
    // Single symbol accents / decorations (Merged)
    // -------------------------
    // Standard prefix: hat -> \hat{$0}$1
    {
        trigger: "\\b(hat|bar|ddot|dot|tilde|vec)\\b",
        replacement: "\\[[0]]{$0}$1",
        options: "rmw"
    },
    // Postfix on symbol/command: xhat -> \hat{x}, \alphahat -> \hat{\alpha}
    {
        trigger: "(\\\\[a-zA-Z]+|[a-zA-Z])(hat|bar|dot|ddot|tilde|vec)",
        replacement: "\\[[1]]{[[0]]}",
        options: "rm",
        priority: 2
    },
    {trigger: "und", replacement: "\\underline{$0}$1", options: "mw"},
    {trigger: "(\\\\[a-zA-Z]+|[a-zA-Z])und", replacement: "\\underline{[[0]]}", options: "rm", priority: 2},

    // Postfix superscripts (*, inv, T)
    {trigger: "(\\\\[a-zA-Z]+|[a-zA-Z])\\*", replacement: "[[0]]^*", options: "rm"},
    {trigger: "inv", replacement: "^{-1}", options: "mw"},
    {trigger: "(\\\\[a-zA-Z]+|[a-zA-Z])inv", replacement: "[[0]]^{-1}", options: "rm", priority: 2},
    {trigger: "T", replacement: "^{\\top}", options: "mw", priority: -1},
    {trigger: "(\\\\[a-zA-Z]+|[a-zA-Z])T", replacement: "[[0]]^{\\top}", options: "rm", priority: 2},

    // Overset
    {trigger: "os", replacement: "\\overset{$0}{$1}$2", options: "mw"},
    {trigger: /(\\[a-zA-Z]+|[=<>~+\-*]|[a-zA-Z])os/, replacement: "\\overset{$0}{[[0]]}$1", options: "rm", priority: 2},

    // -------------------------
    // Auto-close parentheses / brackets / braces
    // -------------------------
    {trigger: "(", replacement: "(${VISUAL})", options: "mA"},
    {trigger: "[", replacement: "[${VISUAL}]", options: "mA"},
    {trigger: "{", replacement: "{${VISUAL}}", options: "mA"},
    {trigger: "(", replacement: "($0)$1", options: "mA"},
    {trigger: "{", replacement: "{$0}$1", options: "mA"},
    {trigger: "[", replacement: "[$0]$1", options: "mA"},
];
