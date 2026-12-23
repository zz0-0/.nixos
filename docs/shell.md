# Terminal 与 fish 速查

配置在哪里改：

- `home-manager/shared/shell.nix` —— fish 缩写、starship、Alacritty、fzf、zoxide
- `home-manager/shared/packages.nix` —— CLI 包（eza、bat、fd、ripgrep 等）
- `home-manager/shared/niri.nix` —— `Mod+Return` 启动终端

生效方式：`./scripts/switch-host.sh zz2`，然后新开终端 / 新开 fish。

## 最先记住的 4 个

| 按键 | 作用 |
|---|---|
| `Ctrl-R` | 用 fzf 模糊搜索历史命令 |
| `Ctrl-T` | 用 fzf 选文件并插入命令行 |
| `Alt-C` | 用 fzf 选目录并进去 |
| `z 关键词` / `zi` | zoxide 按访问频率跳目录 |

其他都是可选的；忘了就用原命令，fish 缩写会在敲空格时原地展开。

## fish

### 缩写（`abbr --show` 可查）

| 输入 | 实际展开 |
|---|---|
| `g` / `ga` / `gc` / `gd` / `gl` / `gp` / `gs` | git / git add / commit / diff / log / push / status |
| `ls` / `ll` / `la` / `tree` | eza（默认带目录优先；`ll`、`la` 带 git 状态） |
| `cat` | `bat -pp`（无行号、无分页） |

### 默认行为

- 右方向键或 `Ctrl+F` 接受整条自动建议；`Alt+右` 接受一个词。
- 补全、语法高亮、历史搜索都是 fish 自带。

### 查看和排查

- `abbr --show`：列出全部缩写
- `starship explain`：解释提示符每一段
- `starship timings`：看哪段拖慢提示符
- `fish_key_reader`：想知道某个按键的表示法时用

## 终端（Alacritty）

| 按键 | 作用 |
|---|---|
| `Ctrl+Shift+C` / `Ctrl+Shift+V` | 复制 / 粘贴 |
| `Ctrl+Shift+F` | 搜索 |
| `Ctrl+±` / `Ctrl+0` | 放大 / 缩小 / 还原字号（Shift 组合也生效） |
| `Alt+Enter` / `F11` | 全屏 |
| `Ctrl+Shift+N`、`Ctrl+Shift+T` | 新窗口 |
| `Ctrl+Shift+W` | 关闭窗口 |
| `Ctrl+Shift+K` | 清滚动历史 |
| `Ctrl+Shift+X` | 进入 Vi 复制模式 |
| `Ctrl+Shift+M` | 隐藏窗口 |
| `Shift+PageUp` / `Shift+PageDown` | 翻滚动历史 |

已知限制：

- Linux 版 Alacritty 0.17 没有原生 tab 和分屏（`CreateNewTab` 等只在 macOS 可用）。原来 WezTerm 的 tab 切换、分屏、命令面板、重载配置快捷键没有对应项；需要 tab/分屏可以另外加 zellij 或 tmux。
- 配色是静态写入的，抄自切换前的 `~/.config/wezterm/colors/dank-theme.toml`。DMS 动态主题目前是关闭的；以后要自动跟主题，需要打开 DMS 动态主题并接上它的 Alacritty 模板。
- 字体走 fontconfig 的 `monospace`，与 NixOS 的默认等宽字体（Noto Sans Mono）一致。

## 工具

| 工具 | 常用法 |
|---|---|
| fd | `fd 模式` 找文件；`fd -e nix` 按扩展名；`fd -t d` 找目录；`fd -H` 包含隐藏文件 |
| ripgrep（`rg`） | `rg 模式` 搜内容；`rg -g '*.nix' 模式` 限定文件；`rg --files` 列文件 |
| fzf | `Ctrl-R` / `Ctrl-T` / `Alt-C`；`fzf --help` |
| zoxide | `z 关键词`、`zi`；`zoxide query -ls` 看记录 |
| eza | 通过 `ls` / `ll` / `la` / `tree` 缩写用；`eza --help` |
| bat | 通过 `cat` 缩写用；也可以 `bat 文件` |
| direnv + nix-direnv | 进入 flake 项目时自动加载 devshell，提示符出现 `❄️` |

试用新工具：`nix run nixpkgs#<包名>`；确认每天用再写进 `home-manager/shared/packages.nix`。
