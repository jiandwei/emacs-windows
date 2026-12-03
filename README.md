# Emacs Linux 配置

本分支从原 Windows 配置迁移而来，保留 Org、Denote、Agenda、Capture、文献引用、LaTeX、Yasnippet、Markdown 和现有按键体系。`master` 仍保留 Windows 版本。

## 环境

- GNU Emacs 30 或更高版本（推荐带原生编译和 Tree-sitter 支持）；GUI、终端和 daemon 均可使用。
- `git`、`ripgrep`、`fd`（Debian/Ubuntu 下可以是 `fdfind`）、`curl`、`gnupg`。
- 科研写作按需安装 Pandoc、Quarto CLI、TeX Live、latexmk、XeLaTeX、Zathura。R、ESS 与 Python/uv 视项目需要使用。
- 不自动修改系统或安装系统软件；先用发行版包管理器安装依赖。旧版发行版可能需要另行安装 Emacs 30+。

Debian/Ubuntu 的依赖示例（不包含 Emacs 本身）：

```bash
sudo apt install git ripgrep fd-find curl gnupg pandoc python3 r-base \
  latexmk texlive-xetex texlive-lang-chinese texlive-extra-utils \
  zathura fonts-dejavu-core fonts-noto-cjk fonts-noto-color-emoji
```

Arch Linux 可使用 pacman 安装对应软件。Iosevka Nerd Font 和 Sarasa Mono SC 为可选字体。

## 首次安装

不要覆盖已有 Emacs 配置或资料库。以下示例将 Linux 配置放在独立目录：

```bash
git clone --branch linux --single-branch https://github.com/jiandwei/emacs-windows.git ~/.config/emacs-linux
cd ~/.config/emacs-linux
bash scripts/tangle.sh --check
bash scripts/tangle.sh
emacs --init-directory="$HOME/.config/emacs-linux"
```

首次正常启动需要访问 ELPA/MELPA 和部分 GitHub 软件包仓库。语法检查不需要安装第三方包。

若要使用 TUNA 镜像：

```bash
EMACS_ELPA_MIRROR=tuna emacs --init-directory="$HOME/.config/emacs-linux"
```

## 科研目录与本地工具

默认笔记目录为 `~/Documents/org`，保留原来的 `agenda/{projects,work,personal}`、`notes` 和 `bibliography/我的文库.bib` 结构。已有资料库可直接指定：

```bash
export EMACS_ORG_ROOT="$HOME/research/org"
emacs --init-directory="$HOME/.config/emacs-linux"
```

GUI 与 daemon 启动时请确保上述环境变量已经设置。配置补充存在的 `~/.local/bin`、`~/.cargo/bin`、`~/.local/share/mise/shims`，并保留系统 PATH。

| 功能 | 可选工具 / 行为 |
| --- | --- |
| Python | `python3`；语法树存在时使用 python-ts-mode；`uv`、`ruff`、`ty` 或 `pylsp` 按需使用 |
| R | `R` 存在时启用 ESS；`arity` 存在时启用对应 LSP 与格式化 |
| C/C++ | `clangd`、`astyle` |
| JS/TS/JSON/CSS/YAML | `prettier`；JSON/YAML LSP 需安装相应服务器 |
| Shell | `shfmt`、`bash-language-server` |
| LaTeX/BibTeX | `latexmk`、`xelatex`、`latexindent`、`bibtex-tidy`；PDF 优先 Zathura，否则 xdg-open |
| Quarto | `.qmd` 用 markdown-mode 编辑，不默认对整个文件执行 Prettier；安装 Quarto CLI 后可在终端 `quarto preview` |
| GPTel | `curl` 存在时使用 curl；凭据优先 `~/.authinfo.gpg` |

LSP 与保存格式化只在已配置工具存在的本地缓冲区自动启用。其他语言可手动使用 `M-x eglot`、`M-x apheleia-format-buffer`。远程 TRAMP 缓冲区不自动启动这些本地工具。

## 更新与验证

```bash
cd ~/.config/emacs-linux
git pull --ff-only origin linux
bash scripts/tangle.sh --check
bash scripts/tangle.sh
```

重新启动 Emacs；若首次启动出现问题，可使用 `emacs --debug-init --init-directory="$HOME/.config/emacs-linux"`。语法检查只验证生成的 Lisp 可被 Emacs 读取，不等于完整第三方包启动/GUI/语言服务器测试。

## 行为变化与安全

- Linux 保留 UTF-8 Unix 子进程编码、压缩 Lisp 加载和 TRAMP 文件处理器；GC 采用有限阈值。
- 不强制改变启动工作目录；字体按图形 frame 检测，缺少首选字体时回退。
- Org Babel 默认确认后执行；LaTeX 导出默认不允许 shell-escape。可信项目确实需要时自行启用。
- 原仓库已跟踪的 `authinfo.gpg` 未读取、修改或删除。建议使用个人 `~/.authinfo.gpg`，不要提交新凭据；若需要移除历史中的敏感资料，应单独处理 Git 历史。
- 首次迁移不要直接覆盖资料库或旧 etc/ 运行状态；可在确认配置启动后逐项迁移。

## 源文件

`init.org` 是唯一主配置源；`init.el` 与 `early-init.el` 由 `scripts/tangle.sh` 生成且不提交。
