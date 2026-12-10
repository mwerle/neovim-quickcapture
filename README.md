# quickcapture.nvim

A lightweight Neovim plugin that captures Ex command outputs (preserving rich
UI highlight colors) and shell outputs into a reusable, mouse-selectable bottom
split.

Designed especially for GUI frontends like **Neovim-Qt** and **Neovide**, where
Neovim's built-in message pager cannot be highlighted with the mouse.

## Features

- **Rich-text capture:** Preserves highlight groups from `:highlight`,
  `:messages`, and error outputs.
- **Shell command support:** Run `:QC !ls -la` without hanging on GUI prompts.
- **Reusable scratch split:** Overwrites a single bottom window instead of
  cluttering your layout. Press `q` inside the split to close it.
- **Zero interference:** Hooks `vim.ui_attach` only for the duration of the
  captured command, so interactive `:confirm` prompts remain unaffected.

## Requirements

- Neovim **0.9.0+**

## Installation

### Neovim 0.12+ (`vim.pack.add`)

```lua
vim.pack.add({ "https://github.com/mwerle/neovim-quickcapture" })
require("quickcapture").setup()
```

### mini.deps

```lua
MiniDeps.later(function()
    MiniDeps.add({ source = "mwerle/neovim-quickcapture" })
    require("quickcapture").setup()
end)
```

### lazy.nvim

```lua
{
  "mwerle/neovim-quickcapture",
  opts = {}, -- Calls require("quickcapture").setup()
}
```

### Built-in `:packadd` (Manual / `opt/` directory)

Clone into `~/.local/share/nvim/site/pack/plugins/opt/quickcapture.nvim`, then
load on demand (for example, inside `ginit.vim` so it only loads in `nvim-qt`):

```vim
packadd neovim-quickcapture
lua require("quickcapture").setup()
```

### GUI-Only Loading (`ginit.vim`)

If you only want `quickcapture` active in `nvim-qt`:

```vim
lua require("quickcapture").setup()
```

## Commands

All commands inherit the configured `command` prefix (default `QC`):

- `:QC {cmd}` — Run an Ex command (e.g. `:QC highlight`) or shell command
  (e.g. `:QC !ls -la`) and capture its output into the bottom split.
- `:QCToggle` — Toggle the QuickCapture output split open or closed.
- `:QCLast` — Re-run the previous Ex command from command-line history and
  display its output in QuickCapture.

## Configuration

Default options:

```lua
require("quickcapture").setup({
  command = "QC",     -- User command name (e.g. :QC map)
  height = 10,        -- Height of the bottom split
  focus = true,       -- Jump cursor to top of output split when opened
  keymaps = {
    prompt = "<leader>qc", -- Opens ':QC ' prompt
    toggle = "<leader>qt", -- Toggles the output split
    last = false,          -- Optional: re-run last Ex command (e.g. "<leader>ql")
  },
})
```

Set `keymaps = false` to disable all default mappings.

## `<Plug>` Mappings

Available even if default keymaps are disabled:

- `<Plug>(QuickCapture)` — Opens command line pre-filled with `:QC `
- `<Plug>(QuickCaptureToggle)` — Toggles the output split window
- `<Plug>(QuickCaptureLast)` — Re-runs the previous Ex command into the output split

## Documentation & Health Check

- Run `:help quickcapture` for full documentation (run `:helptags ALL` if installed manually).
- Run `:checkhealth quickcapture` to verify your Neovim version, configuration status, active keymaps, and clipboard support.

## License

MIT License — see the [LICENSE](LICENSE) file for details.
