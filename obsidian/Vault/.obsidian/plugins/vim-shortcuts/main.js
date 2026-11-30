const { Plugin, Notice, FileView, Scope } = require("obsidian");

module.exports = class VimShortcuts extends Plugin {
  onload() {
    this.vimReady = false;
    this.lastPdfLeaf = null;
    this.leaderScope = null;
    this.leaderTimer = null;
    this.explorerSpaceHandler = null;
    this.explorerScope = null;

    this.addCommand({
      id: "pdf-next-page",
      name: "PDF: Next page",
      repeatable: true,
      checkCallback: (checking) => this.stepPdf(checking, 1),
    });
    this.addCommand({
      id: "pdf-prev-page",
      name: "PDF: Previous page",
      repeatable: true,
      checkCallback: (checking) => this.stepPdf(checking, -1),
    });

    // Wire Ctrl+N / Ctrl+P directly to any menu/modal/popup scope's own ArrowDown/ArrowUp handlers
    this.origPushScope = this.app.keymap.pushScope.bind(this.app.keymap);
    this.app.keymap.pushScope = (scope) => {
      if (scope && scope !== this.app.scope && !scope._kfBound) {
        scope._kfBound = true;
        const bindNav = (ctrlKey, arrowKey) => {
          scope.register(["Ctrl"], ctrlKey, (evt, ctx) => {
            const handler = scope.keys?.find((k) => !k.modifiers && k.key === arrowKey);
            if (!handler) return;
            return handler.func(evt, ctx) ?? false;
          });
        };
        bindNav("n", "ArrowDown");
        bindNav("p", "ArrowUp");
      }
      return this.origPushScope(scope);
    };

    this.app.workspace.onLayoutReady(() => {
      this.registerVim();
      this.patchExplorerScope();
    });
    this.registerEvent(
      this.app.workspace.on("active-leaf-change", (leaf) => {
        this.registerVim();
        this.patchExplorerScope();
        if (leaf?.view?.getViewType?.() === "pdf") this.lastPdfLeaf = leaf;
      })
    );

    // ArrowRight / ArrowLeft and Space+e when a PDF pane is focused
    this.registerDomEvent(
      window,
      "keydown",
      (evt) => {
        if (evt.ctrlKey || evt.metaKey || evt.altKey || evt.shiftKey) return;
        const isSpace = evt.key === " " || evt.code === "Space";
        const isArrow = evt.key === "ArrowRight" || evt.key === "ArrowLeft";
        if (!isSpace && !isArrow) return;
        if (document.querySelector(".modal-container, .menu, .prompt")) return;
        const el = document.activeElement;
        if (el && (el.tagName === "INPUT" || el.tagName === "TEXTAREA" || el.isContentEditable)) return;

        const viewer = this.getPdfViewer(true);
        if (!viewer) return;
        evt.preventDefault();
        evt.stopImmediatePropagation();

        if (isSpace) {
          this.startExplorerLeader();
        } else {
          this.turnPage(viewer, evt.key === "ArrowRight" ? 1 : -1);
        }
      },
      { capture: true }
    );
  }

  onunload() {
    if (this.origPushScope) this.app.keymap.pushScope = this.origPushScope;
    if (this.leaderTimer) clearTimeout(this.leaderTimer);
    if (this.leaderScope) this.app.keymap.popScope(this.leaderScope);
    if (this.explorerScope && this.explorerSpaceHandler) {
      this.explorerScope.unregister(this.explorerSpaceHandler);
    }
  }

  registerVim() {
    if (this.vimReady) return;
    const Vim = window.CodeMirrorAdapter?.Vim;
    if (!Vim) return;

    Vim.defineEx("dictadd", "", () => this.modifyDict("add"));
    Vim.defineEx("dictremove", "", () => this.modifyDict("remove"));
    Vim.defineEx("yankall", "", () => {
      const editor = this.app.workspace.activeEditor?.editor;
      if (!editor) return;
      navigator.clipboard.writeText(editor.getValue());
      new Notice("Copied entire note to clipboard");
    });

    Vim.defineAction("dictaddVisual", (cm) => {
      this.modifyDict("add", cm.getSelection()?.trim());
      Vim.exitVisualMode(cm);
    });
    Vim.defineAction("dictremoveVisual", (cm) => {
      this.modifyDict("remove", cm.getSelection()?.trim());
      Vim.exitVisualMode(cm);
    });

    Vim.map("zg", ":dictadd<CR>", "normal");
    Vim.map("zw", ":dictremove<CR>", "normal");
    Vim.map("zug", ":dictremove<CR>", "normal");
    Vim.mapCommand("zg", "action", "dictaddVisual", {}, { context: "visual" });
    Vim.mapCommand("zw", "action", "dictremoveVisual", {}, { context: "visual" });
    Vim.mapCommand("zug", "action", "dictremoveVisual", {}, { context: "visual" });
    Vim.map("<Space>a", ":yankall<CR>", "normal");
    Vim.defineEx("toggleexplorer", "", () => this.toggleExplorer());
    Vim.map("<Space>e", ":toggleexplorer<CR>", "normal");
    Vim.defineEx("findfiles", "", () => this.app.commands.executeCommandById("switcher:open"));
    Vim.defineEx("findgrep", "", () => this.app.commands.executeCommandById("global-search:open"));
    Vim.map("<Space>ff", ":findfiles<CR>", "normal");
    Vim.map("<Space>fg", ":findgrep<CR>", "normal");
    this.vimReady = true;
  }

  patchExplorerScope() {
    const explorerLeaf = this.app.workspace.getLeavesOfType("file-explorer")[0];
    const scope = explorerLeaf?.view?.scope;
    if (!scope || scope === this.explorerScope) return;

    this.explorerScope = scope;
    const handler = scope.register([], " ", (evt) => {
      const el = document.activeElement;
      if (el && (el.tagName === "INPUT" || el.tagName === "TEXTAREA" || el.isContentEditable)) return;
      evt.preventDefault();
      this.startExplorerLeader();
      return false;
    });

    // Move to index 0 so it runs BEFORE Obsidian's built-in Space handler
    const idx = scope.keys.indexOf(handler);
    if (idx > 0) {
      scope.keys.splice(idx, 1);
      scope.keys.unshift(handler);
    }
    this.explorerSpaceHandler = handler;
  }

  startExplorerLeader() {
    if (this.leaderScope) return;
    const scope = new Scope();
    this.leaderScope = scope;

    const cleanup = () => {
      if (this.leaderTimer) clearTimeout(this.leaderTimer);
      this.leaderTimer = null;
      if (this.leaderScope === scope) {
        this.app.keymap.popScope(scope);
        this.leaderScope = null;
      }
    };

    scope.register([], "e", (evt) => {
      evt.preventDefault();
      cleanup();
      this.toggleExplorer();
      return false;
    });

    // Any other key cancels the leader wait
    scope.register(null, null, () => {
      cleanup();
      return false;
    });

    this.app.keymap.pushScope(scope);
    this.leaderTimer = setTimeout(cleanup, 600);
  }

  isExplorerFocused() {
    const leftSplit = this.app.workspace.leftSplit;
    if (!leftSplit || leftSplit.collapsed) return false;
    const leftEl = leftSplit.containerEl;
    if (leftEl?.contains(document.activeElement)) return true;
    return Boolean(leftEl?.querySelector(".workspace-leaf.mod-active"));
  }

  toggleExplorer() {
    const leftSplit = this.app.workspace.leftSplit;
    if (leftSplit?.collapsed) {
      if (this.app.workspace.getActiveFile()) {
        this.app.commands.executeCommandById("file-explorer:reveal-active-file");
      } else {
        this.app.commands.executeCommandById("file-explorer:open");
      }
      const explorerLeaf = this.app.workspace.getLeavesOfType("file-explorer")[0];
      if (explorerLeaf) {
        this.app.workspace.setActiveLeaf(explorerLeaf, { focus: true });
      }
    } else {
      leftSplit?.collapse();
      const leaf = this.app.workspace.getMostRecentLeaf(this.app.workspace.rootSplit);
      if (leaf) {
        this.app.workspace.setActiveLeaf(leaf, { focus: true });
        setTimeout(() => {
          leaf.view?.editor?.focus();
        }, 50);
      }
    }
  }

  modifyDict(action, selectedWord) {
    const editor = this.app.workspace.activeEditor?.editor;
    let session;
    try { session = window.require?.("electron")?.remote?.getCurrentWebContents?.()?.session; } catch {}
    if (!editor || !session) return;

    let word = selectedWord || editor.getSelection()?.trim();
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
