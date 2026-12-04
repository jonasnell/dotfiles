export default [
    // -------------------------
    // Auto-backslash commands (press Tab to prepend \)
    // -------------------------
    // 1. Standalone symbols & operators -> \command
    {
        trigger: "\\b(mod|gcd|in|forall|exists|infty|log|ln|sin|cos|tan|sec|csc|cot|arcsin|arccos|arctan|sinh|cosh|tanh|min|max|sup|inf|det|dim|ker|im|deg|hom|perp|parallel|mid|subset|subseteq|supset|supseteq|cup|cap|setminus|times|otimes|oplus|approx|equiv|propto|sim|simeq|cong|nabla|partial|ell|wp|Re|Im|to|gets|implies|iff|dots|cdots|vdots|ddots)\\b",
        replacement: "\\[[0]]",
        options: "rmw"
    },

    // 2. Commands that take braces -> \command{$0}$1
    {
        trigger: "\\b(mathrm|mathcal|mathbb|mathbf|mathit|mathsf|mathtt|textbf|textit|texttt|textrm|operatorname|sqrt|overline|underline|widehat|widetilde|overbrace|underbrace)\\b",
        replacement: "\\[[0]]{$0}$1",
        options: "rmw"
    },

    // -------------------------
    // Shorthand aliases for operators / commands
    // -------------------------
    {trigger: "xor", replacement: "\\oplus", options: "mw"},
    {trigger: "notin", replacement: "\\not\\in", options: "mw"},
    {trigger: ".", replacement: "\\cdot", options: "mw"},
    {trigger: "empt", replacement: "\\varnothing", options: "mw"},
    {trigger: "fa", replacement: "\\forall", options: "mw"},
    {trigger: "ex", replacement: "\\exists", options: "mw"},
    {trigger: "qd", replacement: "\\quad", options: "mw"},
    {trigger: "qq", replacement: "\\qquad", options: "mw"},
    {trigger: "qed", replacement: "\\tag*{$\\square$}", options: "mw"},

    // -------------------------
    // Relations, comparisons & arrows
    // -------------------------
    {trigger: "==", replacement: "\\equiv", options: "m"},
    {trigger: "~~", replacement: "\\approx", options: "mA"},
    {trigger: "!=", replacement: "\\neq", options: "m"},
    {trigger: ">=", replacement: "\\geq", options: "m"},
    {trigger: "<=", replacement: "\\leq", options: "m"},
    {trigger: ">>", replacement: "\\gg", options: "m"},
    {trigger: "<<", replacement: "\\ll", options: "m"},
    {trigger: "...", replacement: "\\dots", options: "mA"},
    {trigger: "->", replacement: "\\to", options: "m"},
    {trigger: "<-", replacement: "\\gets", options: "m"},
    {trigger: "<->", replacement: "\\leftrightarrow", options: "m"},
    {trigger: "!>", replacement: "\\mapsto", options: "m"},
    {trigger: "=>", replacement: "\\implies", options: "m"},
    {trigger: "=<", replacement: "\\impliedby", options: "m"},
    {trigger: "<=>", replacement: "\\iff", options: "m"},
    {trigger: "xl", replacement: "\\xleftarrow{$0}$1", options: "mw"},
    {trigger: "xr", replacement: "\\xrightarrow{$0}$1", options: "mw"},

    // -------------------------
    // Greek letters (; = standard, : = variant)
    // -------------------------
    {
        trigger: /;[abgGdDezhqQiklLmnxXpPrsStuUfFcyYoO]|:[eqhrfs]/,
        replacement: (match) => {
            const greek = {
                // Lowercase          Uppercase             Variants (: prefix)
                ";a": "\\alpha",
                ";b": "\\beta",
                ";g": "\\gamma",      ";G": "\\Gamma",
                ";d": "\\delta",      ";D": "\\Delta",
                ";e": "\\varepsilon",                       ":e": "\\epsilon",
                ";z": "\\zeta",
                ";h": "\\eta",
                ";q": "\\theta",      ";Q": "\\Theta",      ":q": "\\vartheta", ":h": "\\vartheta",
                ";i": "\\iota",
                ";k": "\\kappa",
                ";l": "\\lambda",     ";L": "\\Lambda",
                ";m": "\\mu",
                ";n": "\\nu",
                ";x": "\\xi",         ";X": "\\Xi",
                ";p": "\\pi",         ";P": "\\Pi",
                ";r": "\\rho",                              ":r": "\\varrho",
                ";s": "\\sigma",      ";S": "\\Sigma",      ":s": "\\varsigma",
                ";t": "\\tau",
                ";u": "\\upsilon",    ";U": "\\Upsilon",
                ";f": "\\varphi",     ";F": "\\Phi",        ":f": "\\phi",
                ";c": "\\chi",
                ";y": "\\psi",        ";Y": "\\Psi",
                ";o": "\\omega",      ";O": "\\Omega",
            };
            return greek[match[0]];
        },
        options: "rmA"
    },
];
