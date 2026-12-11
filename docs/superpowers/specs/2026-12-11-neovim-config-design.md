# Neovim config from scratch: design

Date: 2026-12-11 · Status: approved by the owner in conversation

## Intent

Replace VS Code with Neovim for daily work without a productivity dip. The owner works mostly through AI coding agents, so the editor is used mainly to **read and navigate agent-written code and make small fixes**. It must still be a fully functional editor when needed: completion, inline errors, formatting, rename, code actions.

The owner's VS Code config is the blueprint for behaviour (not a spec to copy: it carries workarounds that should be fixed, not ported). The old Neovim config (a ThePrimeagen-style setup from mid-2024) is replaced, not patched; nothing in it is muscle memory and several parts are broken on Neovim 0.13.

## Goals

- Navigation first: a clickable file tree, fuzzy file finding, live project search, definitions and references with preview.
- Full editing for the owner's stack: TypeScript/React (Next.js monorepos with Tailwind: colorama, mg-pim, 1881), Go, Rust, Lua, Markdown, JSON, YAML, CSS/HTML.
- Discoverable: which-key shows available keys as you type.
- Familiar where it helps: a tab bar capped at 5 files (VS Code's `workbench.editor.limit`), a status bar, auto-closing brackets, session restore per project.
- Zero manual setup on a new machine, including the headless Mac mini.
- Small enough to read in one sitting and for agents to maintain.

## Non-goals

- Diff review (lazygit and delta do that; Neovim opens lazygit in a float).
- Debugging, test runners, notebooks, AI completion (no Copilot).
- Project-wide search-and-replace UI.

## Anti-goals

- Tinkering to keep it working; behaviour nobody chose (why LazyVim and noice.nvim are out).
- Keys that only work in one terminal (no Cmd keys; must work over SSH).
- Errors or deprecation warnings when opening files (after the first-start install).
- Saving a file changing lines the owner didn't touch (why ESLint fixes are on a key, not on save).

## Constraints

- Neovim 0.13.0 release (Homebrew). Prefer built-ins: `vim.lsp.config` / `vim.lsp.enable`, native `gc` commenting, `vim.diagnostic.jump`, `vim.hl`, LSP default keys, built-in editorconfig.
- Lives in the dotfiles repo at `home/.config/nvim/`. `script/sync` symlinks files one by one; rerun it after adding files. `lazy-lock.json` is committed.
- Ghostty/cmux with Catppuccin Mocha, transparent background; the editor matches.
- Leader key: Space; Neovim-style keys.
- Runtimes from mise (node, go, rust). Formatters prefer project binaries.
- Shared `Brewfile` gains `tree-sitter-cli` (needed by nvim-treesitter `main`) and `stylua`. Xcode command line tools are already step 1 of the README, so a C compiler exists on both machines.

## Approaches considered

1. **Own small config on Neovim 0.13 built-ins (chosen).** ~23 plugins, each chosen; cheap for agents to maintain; matches the lean dotfiles.
2. **LazyVim.** Works out of the box with good docs, but ~30 plugins and behaviour the owner didn't choose. Rejected.
3. **kickstart.nvim.** A ~1000-line teaching file to trim down. Rejected.

## Plugins

| Plugin | Role |
|---|---|
| folke/lazy.nvim | Plugin manager |
| folke/snacks.nvim | Picker (files, live grep, buffers, recent, LSP definitions/references/implementations/type definitions/symbols, diagnostics), explorer (git status and diagnostics per file), lazygit float, notifier |
| saghen/blink.cmp | Completion (LSP, path, snippets, buffer), also inside strings and comments |
| mason-org/mason.nvim, mason-org/mason-lspconfig.nvim, neovim/nvim-lspconfig | mason installs servers; mason-lspconfig `ensure_installed` + automatic enable; nvim-lspconfig only provides server configs for `vim.lsp.config` (never `require("lspconfig")`) |
| b0o/SchemaStore.nvim | JSON/YAML schemas: package.json, tsconfig, GitHub workflows, docker compose |
| nvim-treesitter/nvim-treesitter (`main`) | Parsers and highlighting via the new API |
| stevearc/conform.nvim | Format on save |
| lewis6991/gitsigns.nvim | Changed lines in the gutter, hunk navigation, blame line |
| folke/which-key.nvim | Key hints |
| catppuccin/nvim | Theme (mocha, transparent) |
| nvim-mini/mini.icons | Icons |
| nvim-mini/mini.pairs | Auto-close brackets and quotes (VS Code default) |
| folke/ts-comments.nvim | JSX/TSX comment strings with native `gc` |
| windwp/nvim-ts-autotag | Auto-close and rename JSX/HTML tags |
| folke/flash.nvim | Jump to any visible spot |
| folke/trouble.nvim | Problems panel and TODO list |
| akinsho/bufferline.nvim | Tab bar of open files |
| nvim-lualine/lualine.nvim | Status bar |
| folke/persistence.nvim | Session per directory |
| folke/todo-comments.nvim | Highlight TODO/FIXME |
| brenoprata10/nvim-highlight-colors | Colour previews for hex/rgb/Tailwind classes, as a subtle marker (VS Code: Color Highlight, outline) |

## Language servers, parsers, formatters

- Servers (mason): TypeScript (`vtsls`, the server LazyVim also uses; `ts_ls` only if vtsls misbehaves in colorama), `eslint`, `tailwindcss`, `lua_ls`, `gopls`, `rust_analyzer`, `cssls`, `html`, `jsonls` and `yamlls` (both with SchemaStore).
- Treesitter parsers, installed up front: typescript, tsx, javascript, jsdoc, json, yaml, toml, css, html, markdown, markdown_inline, lua, luadoc, vim, vimdoc, query, bash, go, gomod, rust, graphql, prisma, dockerfile, sql, regex, diff, gitcommit.
- Formatters (conform): prettier for JS/TS/JSX/TSX/CSS/JSON/JSONC/YAML/Markdown/HTML/GraphQL from the project's `node_modules`; `stylua` for Lua (Homebrew); Go and Rust through their LSP (gopls/rust_analyzer use gofmt/rustfmt). With no project prettier, fall back to the LSP formatter, else do nothing silently.

## Behaviour (VS Code blueprint, with workarounds fixed)

- **Tab limit 5:** when a sixth file opens, close the least recently viewed buffer that is unmodified and not shown in a window. Counted across all windows (VS Code counts per group; fine for single-pane use).
- **Format on save** for all formatted types, YAML included.
- **ESLint fixes only on a key** (`Space c l`), never on save.
- **Imports update automatically** when a file is renamed or moved in the explorer (LSP file-rename events; vtsls `updateImportsOnFileMove = "always"`), no prompt.
- **CSS:** validation on, unknown at-rules ignored (Tailwind `@apply`, `@theme`, …).
- **Completion** pops up in code, strings and comments; first item preselected; snippets offered.
- Project TypeScript (`node_modules/typescript`) used when present.
- On save: trim trailing whitespace, ensure final newline.
- `.env*` files highlighted as shell (`sh`).
- Mouse enabled (tree, tabs, splits).
- **Sessions:** saved on quit only when real file buffers are open, never in `$HOME`; restored automatically only when Neovim starts with no file arguments and no piped stdin and a session exists for the directory; special windows (explorer, trouble, picker, lazygit) are never restored. `nvim <file>` opens just that file.
- Markdown preview: `Space m p` opens the current file in cmux's Markdown viewer (`cmux open <file>`), no plugin.
- First start on a new machine may be noisy while plugins, parsers and servers install; the "no warnings" rule applies from the second start.

## Keys (Space = leader; which-key groups: f find, s search, c code, g git, x problems, b buffers, q session, m markdown)

| Key | Action |
|---|---|
| `Space Space` / `Space f f` | Find file |
| `Space /` | Search project as you type |
| `Space ,` / `Space f r` | Open buffers / recent files |
| `Space e` | Toggle file tree (reveals current file) |
| `gd`, `grr`, `gri`, `gy` | Definition, references, implementations, type definition, through the picker with preview |
| `K`, `grn`, `gra` | Hover, rename, code action (built-in) |
| `Space c f`, `Space c l` | Format, apply ESLint fixes |
| `]d` / `[d`, `]h` / `[h` | Next/previous diagnostic (built-in), next/previous git hunk |
| `Space x x`, `Space x t` | Problems panel, TODO list |
| `Space g g`, `Space g b` | lazygit float, blame line |
| `s` (normal, visual, operator-pending) | Flash jump |
| `H` / `L`, `Space b d`, `Space b o` | Previous/next tab, close tab, close other tabs (`H`/`L` replace the rarely used screen-top/bottom motions) |
| `Space q s`, `Space q d` | Restore session, don't save a session for this run |
| `Space m p` | Markdown preview in cmux |

## Migration

- Remove the old config from the repo (git history keeps it), including today's nvim-tree and which-key additions; keep `.stylua.toml`. Namespace for new modules: `config` (options, keymaps, autocmds, lazy) and `plugins` (one file per group).
- Delete the dangling symlinks the old files leave in `~/.config/nvim` (`script/sync` never removes links).
- lazy.nvim cleans old plugins from `~/.local/share/nvim/lazy`; mason's installed servers are reused.

## Verification

- Headless, after first-start install: opening a Lua, TypeScript (in a scratch project and in colorama, read-only) and Markdown file prints no errors or warnings; an LSP client attaches to Lua and TypeScript; treesitter highlighting is active; the picker, explorer and trouble open; the tab limit closes the oldest unmodified buffer when a sixth opens; format on save runs; `lazy-lock.json` is written.
- Manual check list for the owner: mouse in the tree, lazygit float, session restore, imports updating on file move, colour markers on Tailwind classes.

## Left to the builder

- Exact option values beyond those above (relative numbers, scrolloff, etc.), following common sensible defaults.
- If snacks' explorer doesn't handle mouse clicks, use nvim-tree for the tree with the same key.
- If `vtsls` misbehaves in colorama, use `ts_ls`.
