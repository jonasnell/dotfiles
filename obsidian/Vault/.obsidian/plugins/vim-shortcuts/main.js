const { Plugin, Notice, FileView } = require("obsidian");

module.exports = class VimShortcuts extends Plugin {
  onload() {
    this.lastPdfLeaf = null;
    this.leaderTrie = { children: new Map(), action: null };
    this.leaderState = null;
    this.leaderStartEvt = null;
    this.vimrcMtime = null;
    this.latexBound = false;
    this.explorerScope = null;
    this.explorerSpaceHandler = null;

    this.addCommand({ id: "pdf-next-page", name: "PDF: Next page", repeatable: true, checkCallback: (c) => this.stepPdf(c, 1) });
    this.addCommand({ id: "pdf-prev-page", name: "PDF: Previous page", repeatable: true, checkCallback: (c) => this.stepPdf(c, -1) });
    this.addCommand({ id: "toggle-explorer", name: "Toggle file explorer", callback: () => this.toggleExplorer() });
    this.addCommand({ id: "yank-all", name: "Copy entire note to clipboard", callback: () => this.yankAll() });
    this.addCommand({ id: "dict-add", name: "Spellcheck: Add word to dictionary", callback: () => this.modifyDict("add") });
    this.addCommand({ id: "dict-remove", name: "Spellcheck: Remove word from dictionary", callback: () => this.modifyDict("remove") });

    // Wire Ctrl+N / Ctrl+P to any menu/modal/popup scope's ArrowDown / ArrowUp handlers
    this.origPushScope = this.app.keymap.pushScope.bind(this.app.keymap);
    this.app.keymap.pushScope = (scope) => {
      if (scope && scope !== this.app.scope && !scope._kfBound) {
        scope._kfBound = true;
        for (const [ctrlKey, arrowKey] of [["n", "ArrowDown"], ["p", "ArrowUp"]]) {
          scope.register(["Ctrl"], ctrlKey, (evt, ctx) => {
            const handler = scope.keys?.find((k) => !k.modifiers && k.key === arrowKey);
            return handler ? handler.func(evt, ctx) ?? false : undefined;
          });
        }
      }
      return this.origPushScope(scope);
    };

    this.app.workspace.onLayoutReady(() => {
      this.loadVimrcLeaders();
      this.patchExplorerScope();
      this.registerLatexTextObjects();
    });
    this.registerEvent(
      this.app.workspace.on("active-leaf-change", (leaf) => {
        this.cancelLeader();
        this.patchExplorerScope();
        this.registerLatexTextObjects();
        if (leaf?.view?.getViewType?.() === "pdf") this.lastPdfLeaf = leaf;
      })
    );
    this.registerDomEvent(window, "focus", () => this.loadVimrcLeaders());
    this.registerDomEvent(window, "blur", () => this.cancelLeader());
    this.registerDomEvent(window, "mousedown", () => this.cancelLeader(), { capture: true });

    // Global leader handler for non-editor views (PDF, File Explorer, Empty, Reading Mode, etc.)
    // plus ArrowRight / ArrowLeft page turning when a PDF pane is focused
    this.registerDomEvent(
      window,
      "keydown",
      (evt) => {
        if (evt.isComposing || evt === this.leaderStartEvt) return;
        if (this.leaderState) return this.handleLeaderKey(evt);
        if (evt.ctrlKey || evt.metaKey || evt.altKey) return;

        if (/^(Arrow|Home$|End$|Page|[jkgG]$)/.test(evt.key) && !this.isTypingOrModal() && this.isSplitFocused(this.app.workspace.leftSplit)) {
          queueMicrotask(() => requestAnimationFrame(() => this.keepExplorerItemInView()));
        }

        if (evt.shiftKey) return;

        const isSpace = evt.key === " " || evt.code === "Space";
        const isArrow = evt.key === "ArrowRight" || evt.key === "ArrowLeft";
        if ((!isSpace && !isArrow) || this.isTypingOrModal()) return;

        if (isSpace) {
          evt.preventDefault();
          evt.stopImmediatePropagation();
          return this.startLeader(evt);
        }

        const viewer = this.getPdfViewer(true);
        if (!viewer) return;
        evt.preventDefault();
        evt.stopImmediatePropagation();
        this.turnPage(viewer, evt.key === "ArrowRight" ? 1 : -1);
      },
      { capture: true }
    );
  }

  onunload() {
    if (this.origPushScope) this.app.keymap.pushScope = this.origPushScope;
    this.cancelLeader();
    if (this.latexBound && window.CodeMirrorAdapter?.Vim) {
      for (const k of ["i$", "a$", "im", "am", "ie", "ae", "id", "ad"]) try { window.CodeMirrorAdapter.Vim.unmap(k); } catch {}
    }
    if (this.explorerScope && this.explorerSpaceHandler) {
      this.explorerScope.unregister(this.explorerSpaceHandler);
    }
  }

  patchExplorerScope() {
    const scope = this.app.workspace.getLeavesOfType("file-explorer")[0]?.view?.scope;
    if (!scope || scope === this.explorerScope) return;
    this.explorerScope = scope;
    const handler = scope.register([], " ", (evt) => {
      if (this.leaderState) return this.handleLeaderKey(evt), false;
      if (this.isTypingOrModal()) return;
      evt.preventDefault();
      evt.stopImmediatePropagation();
      this.startLeader(evt);
      return false;
    });
    const idx = scope.keys?.indexOf(handler);
    if (idx > 0) {
      scope.keys.splice(idx, 1);
      scope.keys.unshift(handler);
    }
    this.explorerSpaceHandler = handler;
  }

  isTypingOrModal() {
    if (document.querySelector(".modal-container, .menu, .prompt")) return true;
    const el = document.activeElement;
    if (!el) return false;
    if (el.isContentEditable || el.closest?.(".cm-editor")) return true;
    if (["INPUT", "TEXTAREA", "SELECT", "BUTTON", "VIDEO", "AUDIO"].includes(el.tagName)) return true;
    return ["textbox", "combobox", "searchbox"].includes(el.getAttribute?.("role"));
  }

  registerLatexTextObjects() {
    const Vim = window.CodeMirrorAdapter?.Vim;
    if (!Vim || this.latexBound) return;
    this.latexBound = true;
    Vim.defineMotion("latexObj", (cm, head, { obj, inner }, vim) => {
      const r = this.findLatexObj(obj, cm.getValue(), cm.indexFromPos(head), inner);
      if (!r || (vim?.visualMode && r[1] <= r[0])) return;
      return [cm.posFromIndex(r[0]), cm.posFromIndex(vim?.visualMode ? r[1] - 1 : r[1])];
    });
    for (const [k, obj] of [["$", "math"], ["m", "math"], ["e", "env"], ["d", "delim"]]) {
      Vim.mapCommand("i" + k, "motion", "latexObj", { obj, inner: true });
      Vim.mapCommand("a" + k, "motion", "latexObj", { obj, inner: false });
    }
  }

  findLatexObj(obj, text, pos, inner) {
    const trim = (s, e) => {
      s += text.slice(s, e).match(/^[ \t]*\r?\n/)?.[0].length || 0;
      e -= text.slice(s, e).match(/\r?\n[ \t]*$/)?.[0].length || 0;
      return [s, Math.max(s, e)];
    };
    if (obj === "math") {
      let open = -1, d = 0, next = null, lineEnd = text.indexOf("\n", pos);
      if (lineEnd < 0) lineEnd = text.length;
      for (let i = 0; i < text.length; ) {
        if (text[i] === "\\") { i += 2; continue; }
        if (d === 1 && text[i] === "\n" && text[i + 1] === "\n") { open = -1; d = 0; i++; continue; }
        if (text[i] !== "$") { i++; continue; }
        const dbl = text[i + 1] === "$";
        if (open < 0) { open = i; d = dbl ? 2 : 1; i += d; }
        else if (d === 1 || dbl) {
          const r = inner ? (d === 2 ? trim(open + 2, i) : [open + 1, i]) : [open, i + d];
          if (pos >= open && pos < i + d) return r;
          if (!next && open > pos && open < lineEnd) next = r;
          i += d; open = -1; d = 0;
        } else i++;
      }
      return next;
    }
    const re = obj === "env" ? /\\(begin|end)\{([^{}]+)\}/g : /\\(left|right)(?:\\(?:[a-zA-Z]+|.)|[^\s\\])/g;
    const stack = [];
    for (const m of text.matchAll(re)) {
      if (m[1] === "begin" || m[1] === "left") stack.push([m[2], m.index, m.index + m[0].length]);
      else for (let k = stack.length - 1; k >= 0; k--) {
        if (obj === "env" && stack[k][0] !== m[2]) continue;
        const [, oStart, iStart] = stack.splice(k, 1)[0], oEnd = m.index + m[0].length;
        if (pos >= oStart && pos < oEnd) return inner ? (obj === "env" ? trim(iStart, m.index) : [iStart, m.index]) : [oStart, oEnd];
        break;
      }
    }
  }

  async loadVimrcLeaders(force = false) {
    const adapter = this.app.vault?.adapter;
    if (!adapter) return;
    try {
      if (!(await adapter.exists(".obsidian.vimrc"))) {
        this.vimrcMtime = null;
        this.leaderTrie = { children: new Map(), action: null };
        return;
      }
      const mtime = (await adapter.stat(".obsidian.vimrc"))?.mtime ?? null;
      if (!force && mtime !== null && mtime === this.vimrcMtime) return;
      this.vimrcMtime = mtime;
      this.leaderTrie = this.parseVimrcLeaders(await adapter.read(".obsidian.vimrc"));
    } catch {}
  }

  parseVimrcLeaders(content) {
    const lines = content.split(/\r?\n/).map((l) => l.trim()).filter((l) => l && !l.startsWith('"'));
    const exmaps = new Map();
    for (const line of lines) {
      const m = line.match(/^exmap\s+(\S+)\s+obcommand\s+(\S+)/i);
      if (m) exmaps.set(m[1], m[2]);
    }

    const root = { children: new Map(), action: null };
    for (const line of lines) {
      const m = line.match(/^(?:n?noremap|nmap|map)\s+<(?:Space|Leader)>(\S+)\s+:([^\s<]+)\s*<CR>\s*$/i);
      const commandId = m && exmaps.get(m[2]);
      if (!commandId) continue;

      const seq = m[1].replace(/<Space>/gi, " ");
      if (seq.includes("<")) continue;

      let node = root;
      for (const key of seq) {
        if (!node.children.has(key)) node.children.set(key, { children: new Map(), action: null });
        node = node.children.get(key);
      }
      node.action = () => this.executeLeaderCommand(commandId);
    }
    return root;
  }

  startLeader(evt = null) {
    this.cancelLeader();
    if (!this.leaderTrie.children.size) return;
    this.leaderStartEvt = evt;
    this.leaderState = { node: this.leaderTrie, timer: null };
    this.resetLeaderTimer();
  }

  resetLeaderTimer() {
    if (!this.leaderState) return;
    clearTimeout(this.leaderState.timer);
    this.leaderState.timer = setTimeout(() => {
      const action = this.leaderState?.node?.action;
      this.cancelLeader();
      action?.();
    }, 1000);
  }

  cancelLeader() {
    this.leaderStartEvt = null;
    if (!this.leaderState) return;
    clearTimeout(this.leaderState.timer);
    this.leaderState = null;
  }

  handleLeaderKey(evt) {
    if (["Shift", "Control", "Alt", "Meta"].includes(evt.key)) return;
    if (evt.repeat && (evt.key === " " || evt.code === "Space") && this.leaderState.node === this.leaderTrie) {
      evt.preventDefault();
      evt.stopImmediatePropagation();
      return;
    }
    if (evt.ctrlKey || evt.metaKey || evt.altKey) return this.cancelLeader();

    evt.preventDefault();
    evt.stopImmediatePropagation();
    if (evt.key === "Escape") return this.cancelLeader();

    const next = this.leaderState.node.children.get(evt.key);
    if (!next) {
      const fallback = this.leaderState.node.action;
      this.cancelLeader();
      return fallback?.();
    }
    if (!next.children.size) {
      this.cancelLeader();
      return next.action?.();
    }
    this.leaderState.node = next;
    this.resetLeaderTimer();
  }

  executeLeaderCommand(commandId) {
    if (commandId === "workspace:close") {
      for (const split of [this.app.workspace.leftSplit, this.app.workspace.rightSplit]) {
        if (this.isSplitFocused(split)) return this.collapseSplitAndRefocus(split);
      }
    }
    this.app.commands.executeCommandById(commandId);
  }

  isSplitFocused(split) {
    if (!split || split.collapsed) return false;
    const el = split.containerEl;
    return Boolean(el?.contains(document.activeElement) || el?.querySelector(".workspace-leaf.mod-active"));
  }

  collapseSplitAndRefocus(split) {
    split?.collapse();
    const leaf = this.app.workspace.getMostRecentLeaf(this.app.workspace.rootSplit);
    if (!leaf) return;
    this.app.workspace.setActiveLeaf(leaf, { focus: true });
    setTimeout(() => leaf.view?.editor?.focus(), 50);
  }

  toggleExplorer() {
    const leftSplit = this.app.workspace.leftSplit;
    if (!leftSplit?.collapsed) return this.collapseSplitAndRefocus(leftSplit);
    this.app.commands.executeCommandById(
      this.app.workspace.getActiveFile() ? "file-explorer:reveal-active-file" : "file-explorer:open"
    );
    const explorerLeaf = this.app.workspace.getLeavesOfType("file-explorer")[0];
    if (explorerLeaf) this.app.workspace.setActiveLeaf(explorerLeaf, { focus: true });
  }

  keepExplorerItemInView() {
    const c = this.app.workspace.getLeavesOfType("file-explorer")[0]?.view?.containerEl?.querySelector(".nav-files-container");
    const el = c?.querySelector(".tree-item-self.has-focus");
    if (!c || !el) return;
    const pad = 16, cr = c.getBoundingClientRect(), r = el.getBoundingClientRect();
    if (r.bottom > cr.bottom - pad) c.scrollTop += r.bottom - (cr.bottom - pad);
    else if (r.top < cr.top + pad) c.scrollTop -= cr.top + pad - r.top;
  }

  yankAll() {
    const editor = this.app.workspace.activeEditor?.editor;
    if (!editor) return;
    navigator.clipboard.writeText(editor.getValue());
    new Notice("Copied entire note to clipboard");
  }

  modifyDict(action) {
    const editor = this.app.workspace.activeEditor?.editor;
    let session;
    try { session = window.require?.("electron")?.remote?.getCurrentWebContents?.()?.session; } catch {}
    if (!editor || !session) return;

    let word = editor.getSelection()?.trim();
    if (!word) {
      const { line, ch } = editor.getCursor();
      for (const m of (editor.getLine(line) || "").matchAll(/[\p{L}\p{N}]+(?:['’][\p{L}\p{N}]+)*/gu)) {
        if (ch >= m.index && ch <= m.index + m[0].length) {
          word = m[0];
          break;
        }
      }
    }
    if (!word) return new Notice("No word under cursor.");

    if (action === "add") {
      session.addWordToSpellCheckerDictionary(word);
      new Notice(`Added "${word}" to dictionary`);
    } else {
      session.removeWordFromSpellCheckerDictionary(word);
      new Notice(`Removed "${word}" from dictionary`);
    }
  }

  getPdfViewer(activeOnly = false) {
    const extract = (v) =>
      v?.getViewType?.() === "pdf" ? v.viewer?.child?.pdfViewer?.pdfViewer || v.viewer?.child?.pdfViewer : null;

    const active = extract(this.app.workspace.getActiveViewOfType(FileView));
    if (active || activeOnly) return active;

    const leaves = this.app.workspace.getLeavesOfType("pdf");
    const isVisible = (l) => Boolean(l?.containerEl?.offsetParent);
    const target =
      (leaves.includes(this.lastPdfLeaf) && isVisible(this.lastPdfLeaf) && this.lastPdfLeaf) ||
      leaves.find(isVisible) ||
      leaves[0];
    return extract(target?.view);
  }

  stepPdf(checking, delta) {
    const viewer = this.getPdfViewer(false);
    if (!viewer) return false;
    if (!checking) this.turnPage(viewer, delta);
    return true;
  }

  turnPage(viewer, delta) {
    if (delta > 0) viewer.nextPage ? viewer.nextPage() : (viewer.currentPageNumber = Math.min(viewer.pagesCount, viewer.currentPageNumber + 1));
    else viewer.previousPage ? viewer.previousPage() : (viewer.currentPageNumber = Math.max(1, viewer.currentPageNumber - 1));
  }
};
