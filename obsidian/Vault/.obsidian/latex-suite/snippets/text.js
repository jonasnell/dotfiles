export default [
    // -------------------------
    // Enter math mode
    // -------------------------
    {trigger: "mk", replacement: "$$0$$1", options: "tw"},
    {trigger: "dm", replacement: "$$\n$0\n$$", options: "tw"},
    {trigger: /(^|\s)\$/, replacement: "[[0]]$$0$$1", options: "rtA"},
    {trigger: "$$", replacement: "$$\n$0\n$", options: "mA", priority: 10},

    // -------------------------
    // Text & Insert mode snippets
    // -------------------------
    {trigger: "wsk", replacement: "Wahrscheinlichkeit", options: "tw", priority: 10},

    // Unified Heading + Slide Number: supports BOTH "###52" and "3#52" (or "3#")
    {
        trigger: /^(?:(#{1,6})|([1-6])#)(\S*)[ \t]*/m,
        replacement: (match) => {
            const hashes = match[1] || '#'.repeat(Number(match[2]));
            const slide = match[3];
            return slide ? `${hashes} $0 (${slide})\n- $1` : `${hashes} $1 ($0)\n- $2`;
        },
        options: "rt"
    },
];
