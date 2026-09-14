export EDITOR="nvim"
export GOPATH="$HOME/go"
export GOMODCACHE="$HOME/go/pkg/mod"
export DOTFILES_DIR="$HOME/dotfiles"

export FZF_DEFAULT_OPTS="
  --color=fg:#908caa,bg:#191724,hl:#ebbcba
  --color=fg+:#e0def4,bg+:#26233a,hl+:#ebbcba
  --color=border:#403d52,header:#31748f,gutter:#191724
  --color=spinner:#f6c177,info:#9ccfd8,separator:#403d52
  --color=pointer:#c4a7e7,marker:#eb6f92,prompt:#908caa"

export PATH="$HOME/bin:$HOME/.local/bin:$HOME/go/bin:$PATH"

# Homebrew (Apple Silicon)
eval "$(/opt/homebrew/bin/brew shellenv)"
