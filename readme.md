# Dotfiles

## Nvim

Neovim config (lazy.nvim) focused on **C#** (Roslyn) and **TypeScript** (vtsls, ESLint, Prettier).

### Requirements

| Tool | Why |
|---|---|
| **Neovim >= 0.12** | nvim-treesitter (`main` branch) and `vim.lsp.config` need it |
| **git, curl, tar, unzip** | lazy.nvim and Mason download things with these |
| **A C compiler** (clang or gcc) | compiles treesitter parsers. On macOS, clang from the Xcode Command Line Tools is fine. |
| **tree-sitter-cli** | nvim-treesitter builds parsers with it. Install via your package manager, **not npm**. |
| **ripgrep (`rg`)** | Telescope `live_grep` (`<C-f>`) and `grep_string` |
| **fd** | faster Telescope `find_files` (`<leader>ff`). Optional but recommended. |
| **Node.js + npm** | Mason installs vtsls, eslint and prettier through npm |
| **.NET SDK 10** | Roslyn language server (C#). Only needed if you write C#. |

### macOS

```sh
xcode-select --install
brew install neovim git ripgrep fd tree-sitter-cli node
brew install --cask dotnet-sdk   # for C#

git clone <this-repo> ~/ideav/ideavimrc
mkdir -p ~/.config
ln -s ~/ideav/ideavimrc/nvim ~/.config/nvim
```

### Linux (Fedora / Debian / Ubuntu)

Distro packages for Neovim are often too old (this config needs 0.12+). Install it from the
[release tarball](https://github.com/neovim/neovim/releases) or an AppImage instead.

```sh
# Fedora
sudo dnf install -y gcc git curl tar unzip ripgrep fd-find tree-sitter-cli dotnet-sdk-10.0

# Debian / Ubuntu
sudo apt update
sudo apt install -y gcc git curl tar unzip ripgrep fd-find
#   tree-sitter-cli: `cargo install tree-sitter-cli` or a release binary (not npm)
#   fd is installed as `fdfind` on Debian/Ubuntu. Symlink it:  ln -s $(which fdfind) ~/.local/bin/fd

# Node.js (via nvm)
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.5/install.sh | bash
source ~/.bashrc
nvm install --lts && nvm use --lts

git clone <this-repo> ~/ideav/ideavimrc
mkdir -p ~/.config
ln -s ~/ideav/ideavimrc/nvim ~/.config/nvim
```

### Windows (untested)

This config hasn't been run on Windows. The easiest route is **WSL2** and the Linux steps above.
Native Windows should work in principle, with these differences:

- Config path is `%LOCALAPPDATA%\nvim`. Link it with `mklink /J "%LOCALAPPDATA%\nvim" <repo>\nvim`
  (a junction needs no admin rights).
- Install with winget or scoop: `neovim git ripgrep fd tree-sitter nodejs dotnet-sdk-10`.
- Treesitter parsers need a C compiler: `zig`, mingw-w64 or MSVC Build Tools.
- `<leader>cc` (compile current C file) calls `gcc` and `./name`, so it won't work as written.

### First launch

1. Open `nvim`. lazy.nvim installs the plugins.
2. Mason installs: `lua_ls`, `clangd`, `roslyn_ls`, `marksman`, `vtsls`, `eslint`, `html`, `cssls`, and `prettier`.
3. Treesitter parsers (including `c_sharp`) install in the background. Wait for them to finish.
4. Restart nvim, then run `:checkhealth` to verify.

If plugins ever break after a Neovim upgrade, run `:Lazy sync` and commit the updated `lazy-lock.json`.

### Language setup

- **C#**: Roslyn (`roslyn_ls`). If nvim is opened in a folder that directly contains a `.sln`, `.slnx`
  or `.csproj`, Roslyn **starts in the background at launch** (about 3 s to load, about 350 MB RAM or more),
  so it's ready by the time you open a `.cs` file. To disable this, delete the `VimEnter` block in
  `nvim/lua/plugins/lsp.lua`. Roslyn also needs a `.sln` or `.csproj` somewhere above the file.
  Formatting uses Roslyn's LSP formatter.
- **TypeScript**: `vtsls` (language server), `eslint` (linting) and `prettier` (formatting, via conform.nvim).
- **Inlay hints** are enabled for both.

### Key reference (leader = `<Space>`)

| Key | Action |
|---|---|
| `<C-f>` | Telescope live grep |
| `<leader>ff` / `fr` / `fc` | find files / recent files / word under cursor |
| `<leader>r` | format (prettier for TS, Roslyn for C#) |
| `<leader>e` | show the diagnostic under the cursor |
| `<leader>q` | LSP hover |
| `<leader>b` | go to definition |
| `<leader>tn` / `tf` / `tl` | test: nearest / file / last |
| `<leader>ts` / `to` / `tO` | test: summary / output / output panel |
| `to` / `tx` / `tf` | (normal mode) new tab / close tab / current buffer in a new tab |

### macOS: Cmd as Ctrl (WezTerm)

Neovim in a terminal never receives the Cmd key, so the remap lives in the terminal config
(`~/.wezterm.lua`, not part of this repo):

```lua
for _, key in ipairs({ "f", "h", "j", "k", "l", "w", "d", "u", "o", "r", "e", "y", "b", "/" }) do
    table.insert(config.keys, {
        key = key,
        mods = "CMD",
        action = wezterm.action.SendKey({ key = key, mods = "CTRL" }),
    })
end
```

Cmd+C, V, Q, T, N and A are left alone so copy and paste keep working.
