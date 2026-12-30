# Entenvim

A modular Neovim 0.13 configuration. Editing, diagnostics, LSP completion, and
highlighting with bundled parsers work without downloading plugins.

## Theme

**Mallard** pairs a dark pond background with green keywords, blue functions,
and golden types. It loads by default and needs no plugins. Edit the palette in
[`colors/mallard.lua`](colors/mallard.lua) and run `:colorscheme mallard` to
see your changes.

## Try it

Run this from the `entenvim` directory to use a separate profile.

```sh
XDG_CONFIG_HOME="$(dirname "$PWD")" NVIM_APPNAME=entenvim nvim init.lua
```

To use this checkout as the default configuration, run the following from the
same directory. The guard leaves any existing configuration or symlink alone.

```sh
mkdir -p "$HOME/.config"
if [ ! -e "$HOME/.config/nvim" ] && [ ! -L "$HOME/.config/nvim" ]; then
  ln -s "$PWD" "$HOME/.config/nvim"
fi
```

## Optional plugins

Run `:EntenInstall` inside Neovim, review the Git downloads, and restart the
same profile. Neovim's `vim.pack` records revisions in `nvim-pack-lock.json`.
Keep this file with the configuration. Use `:packupdate` to review upgrades.

- [mini.nvim](https://github.com/nvim-mini/mini.nvim) supplies the file picker, Git diff view, and status line. Install ripgrep for live search.
- [conform.nvim](https://github.com/stevearc/conform.nvim) runs formatters on demand. Formatting falls back to the attached language server.
- [nvim-dap](https://github.com/mfussenegger/nvim-dap) runs the debug adapters listed below.
- [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter/tree/main) manages extra parsers. Install the Tree-sitter CLI and a C compiler, then run `:TSInstall cpp rust python go latex`. Reopen the files after installation. Run `:TSUpdate` after plugin updates.

## Obsidian

With mini.nvim installed, run `nvim +Obsidian` from your shell or press
`Space oo` in Neovim. Type part of a note's name and press Enter to edit it.
Use `:w` to save directly to the vault. Your project directory stays the same.

| Keys | Action |
| --- | --- |
| `Space oo` | Find a note by name or folder |
| `Space og` | Search note text and jump to a matching line |
| `Space on` | Open a new note at the vault root or edit an existing one with that title |

On macOS, Entenvim reads Obsidian's most recently used local vault. To choose
a specific vault, set `OBSIDIAN_VAULT` to its absolute path before starting
Neovim. Hidden files and folders are skipped. Text search uses ripgrep when
available and otherwise filters note lines with mini.pick.

### Wikilinks

In a vault note, type `[[` to see note titles. Narrow the list by typing,
select with Ctrl-N or Ctrl-P, and accept with Ctrl-Y. Use Ctrl-Space to reopen
the menu. Duplicate titles include their folders.

Type `[[Note#` for headings and block IDs in another note, or `[[#` for the
current note. Place the cursor on a link and press `gf` to follow it.
Links such as `[[Note#Heading|label]]` and `[[Note#^block-id]]` work too.

## Language tools

Install the tools you use on your PATH and restart Neovim. Check attached
servers with `:checkhealth vim.lsp` and formatters with `:ConformInfo`.

| Language | Server executable | Formatter | Debug adapter |
| --- | --- | --- | --- |
| C and C++ | `clangd` | `clang-format` | `lldb-dap` or `xcrun lldb-dap` on macOS |
| Rust | `rust-analyzer` | `rustfmt` | Same as C++ |
| Python | `basedpyright-langserver` | `ruff` | `debugpy-adapter` |
| Go | `gopls` | `gofmt` | `dlv` |
| LaTeX | — | `latexindent` | — |
| Lua | — | `stylua` | — |

For Rust installed with rustup, run `rustup component add rust-analyzer` in
the project if `rustup which rust-analyzer` fails.

## Keys

Space is the leader. Formatting runs only when requested.

| Keys | Action |
| --- | --- |
| `Space e` | Browse the current file's directory |
| `Space h` | Clear search highlights |
| `Space d` / `Space q` | Show diagnostics on the line / list buffer diagnostics |
| `[d` / `]d` | Previous / next diagnostic |
| `gd` / `K` | Go to definition / hover with LSP |
| `grn` / `gra` / `grr` | Rename / code actions / references |
| `Ctrl-Space` in insert mode | Request LSP completion |
| `Space fm` | Format the buffer |
| `Space ff` / `Space fb` / `Space fg` | Find files / buffers / project text with mini.pick |
| `Space go` | Toggle the mini.diff overlay |
| `F5` / `Shift-F5` / `F9` | Start or continue / stop / toggle breakpoint |
| `F10` / `F11` / `Shift-F11` | Step over / into / out |

## Where to make changes

- `init.lua` sets the leader and loads modules in order.
- `lua/core/` contains general options, keymaps, and autocommands.
- `lua/plugins/init.lua` lists packages. Sibling modules configure each feature.
- `lua/config/` controls LSP activation and diagnostic display.
- `after/lsp/` defines each native language server. Add its name to `lua/config/lsp.lua` to enable it.
- `after/ftplugin/` holds local editing defaults for individual filetypes.
