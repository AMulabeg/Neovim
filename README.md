# Neovim Configuration

My Lua-based Neovim setup: fast fuzzy finding, buffer-based file navigation,
LSP completion, Git tools, shared themes, and Pi coding-agent integration.
Plugins are managed with [lazy.nvim](https://github.com/folke/lazy.nvim).

## Preview

<img width="1920" alt="Neovim configuration preview" src="https://github.com/AMulabeg/Neovim/assets/114394694/22d043c8-b005-4cde-a726-65cfc59aa42b">

## Requirements

- **Neovim 0.11+** for the `vim.lsp.config` / `vim.lsp.enable` configuration.
- Git, `fzf`, and `ripgrep`; `fd` is recommended for file finding.
- A Nerd Font configured in your terminal, such as JetBrainsMono Nerd Font Mono.
- A C compiler and the build tools required by installed parsers/plugins.
- Language runtimes as needed: Python, Node.js/npm, Go, or GHC/Haskell tooling.
- Optional: Pi, tmux, and the local `pi-tmux` helper for agent popups.

## Installation

Back up any existing `~/.config/nvim` before cloning:

```sh
git clone https://github.com/AMulabeg/Neovim.git ~/.config/nvim
nvim
```

The first launch bootstraps lazy.nvim and installs plugins. Use `:Lazy` to inspect
plugins, `:Mason` to inspect language tools, and `:checkhealth` to troubleshoot.
Review personal paths in plugin configurations before adopting the setup.

## Features

| Area | Tools |
| --- | --- |
| Files and search | Oil, fzf-lua, ripgrep |
| Completion and LSP | blink.cmp, nvim-lspconfig, Mason, lazydev |
| Syntax and editing | Treesitter, auto-tagging, commenting, nvim-surround |
| Formatting and linting | conform.nvim, nvim-lint |
| Git | Gitsigns, Neogit, git-blame |
| Navigation and diagnostics | Aerial, Trouble, TODO comments, which-key |
| Notes | Obsidian and Markdown plugins |
| UI | Lualine, icons, shared theme-picker integration |
| Agent | Pi commands, file questions, and selection review |

Mason requests clangd, Ruff, Jedi, gopls, and lua-language-server, plus formatting
tools. Haskell LSP is configured separately and requires `haskell-language-server`
on PATH. Conform formats on save; explicit formatter mappings cover JSON, Lua,
Python, and C. Other languages may use an attached LSP's formatter.

## Keybindings

Leader is **Space**. Plugin-specific mappings are defined beside each plugin.

| Key | Action |
| --- | --- |
| `jk` (Insert) | Leave Insert mode |
| `-` | Open the parent directory in Oil |
| `<leader>ff` | Find files |
| `<leader>fs` | Live grep |
| `<leader>fr` / `<leader>fb` | Recent files / buffers |
| `<leader>ft` / `<leader>fa` | TODO search / code outline |
| `gd` / `gR` / `gi` | LSP definitions / references / implementations |
| `K` | Hover documentation |
| `<leader>ca` / `<leader>rn` | Code actions / rename |
| `<leader>mp` | Format file or selected range |
| `<leader>sv` / `<leader>sh` | Vertical / horizontal split |
| `<leader>sm` / `<leader>sx` | Toggle maximized split / close split |
| `<Tab>` / `<leader><Tab>` | Next / previous buffer |
| `<leader>bd` | Delete buffer |

## Pi integration

Install [Pi](https://pi.dev), make `pi` available on PATH, and authenticate with
`/login` inside Pi.

| Key or command | Action |
| --- | --- |
| `<leader>ap` | Open Pi; in Visual mode, review the selection |
| `<leader>aP` | Open Pi in a side pane |
| `<leader>aa` | Ask a question with the file path and cursor line |
| `:Pi [prompt]` | Open Pi with an optional prompt |
| `:PiSplit [prompt]` | Open a Pi side pane with an optional prompt |

Inside tmux, the integration uses **`pi-tmux` when that helper is installed**.
It is a separate local helper, not bundled in this repository. Without it, or
outside tmux, Pi opens in a Neovim terminal split. Press `Ctrl-\` followed by
`Ctrl-n` to leave terminal mode.

Sessions continue from the most recent Pi conversation in Neovim's working
directory (`:pwd`). Selection review includes unsaved buffer text; file questions
refer to the file on disk. Neovim checks for external changes when you return,
without silently overwriting modified buffers. Save or review your work before
asking an agent to edit the same file.

Optional tmux status indicators and completion notifications are documented in
[Dotfiles](https://github.com/AMulabeg/Dotfiles/blob/main/.config/tmux/PI.md);
they require a separate Pi extension.

## Layout and customization

```text
init.lua
lua/mulabeg/
├── core/
│   ├── options.lua
│   ├── keymaps.lua
│   └── pi.lua
├── lazy.lua
└── plugins/
    └── lsp/
```

- `core/`: editor settings, mappings, and Pi integration.
- `plugins/`: individual lazy.nvim specifications and plugin mappings.
- `lazy-lock.json`: pinned plugin revisions.
- `plugins/theme-picker.lua`: watches `~/.config/theme-picker/current` for live
  theme changes, defaulting to Gruber Darker. Other configured themes include
  Catppuccin Mocha, Tokyo Night, Nord, One Dark, Rose Pine, and Gruvbox.

Use `:Lazy sync` after changing plugin specs. OpenCode is no longer configured;
`:Lazy clean` can remove an old installation left on disk.

## License

[MIT](LICENSE).
