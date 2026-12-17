# History
HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000
setopt EXTENDED_HISTORY
setopt HIST_EXPIRE_DUPS_FIRST
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE
setopt SHARE_HISTORY

export DOTFILES_DIR="$HOME/dotfiles"
export EDITOR="nvim"
export FZF_DEFAULT_OPTS="
  --color=fg:#908caa,bg:#191724,hl:#ebbcba
  --color=fg+:#e0def4,bg+:#26233a,hl+:#ebbcba
  --color=border:#403d52,header:#31748f,gutter:#191724
  --color=spinner:#f6c177,info:#9ccfd8,separator:#403d52
  --color=pointer:#c4a7e7,marker:#eb6f92,prompt:#908caa"
export GOPATH="$HOME/go"
export GOMODCACHE="$HOME/go/pkg/mod"
export PATH="$HOME/bin:$HOME/.local/bin:$HOME/go/bin:$PATH"

# Aliases — editors
alias n="nvim"
alias nvimconfig="nvim ~/.config/nvim/"
alias ghosttyconfig="nvim ~/dotfiles/.config/ghostty/config"

# Aliases — navigation
alias ..="cd .."
alias ...="cd ../../"
alias ....="cd ../../../"
alias proj="cd $HOME/github/"

# Aliases — git
alias gp="git push"
alias gs="git status"
alias gd="git diff"
alias ga="git add -p"
alias gc="git_commit_m"
alias gca="git commit --amend"
alias gcan="git commit --amend --no-edit"
alias gco="git checkout"
alias gcb="git checkout -b"
alias dog="git log --oneline --all --decorate --graph"
alias gg="git branch | fzf | xargs -n 1 git checkout"
alias gbd="git branch -D"
alias gpf="git push --force-with-lease"
alias gcpf="git add . && git commit --amend --no-edit && git push --force-with-lease"
alias glc="git log --oneline | head -n 1 | awk '{print \$1}' | tr -d '\n' | cut -c -7"
alias prw="gh pr view --web"
alias Prw="gh pr view --web"
alias PRw="gh pr view --web"
alias rw="gh repo view --web"
alias ghpc="gh pr create"
alias ghrw="gh run list --status=completed --limit 1| awk '{print \$6}'"

# Aliases — files
alias lt="eza --tree --level=2 --long --icons"
alias ls="eza -l --icons"
alias la="eza -l --icons -a"

# Aliases — tools
alias k="kubecolor"
alias tf="terraform"
alias tg="terragrunt"
alias kill9042="lsof -ti :9042 | xargs kill -9"
alias dockerkill="docker stop \$(docker ps -a -q)"

# Aliases — macOS
alias reload="source ~/.zshrc"
alias clc="git log --oneline | head -n 1 | awk '{print \$1}' | tr -d '\n' | cut -c -7 | pbcopy"
alias copy="copy_file_to_clipboard"

# Auto-attach to tmux on interactive shells
if [[ -t 1 && -z "$TMUX" ]]; then
  tmux attach || tmux new
fi

# direnv
command -v direnv &>/dev/null && eval "$(direnv hook zsh)"

export HOMEBREW_NO_UPGRADE_AUTO_UPDATES_CASKS=1

# Secrets (API keys, tokens — never committed, decrypted to ~/.local/secrets/)
[[ -f "$HOME/.local/secrets/shell-secrets" ]] && source "$HOME/.local/secrets/shell-secrets"

# zsh completion system
autoload -Uz compinit && compinit

# kubectl completion
[[ $commands[kubectl] ]] && source <(kubectl completion zsh)

# bashcompinit (needed for some CLI completions e.g. terraform)
autoload -U +X bashcompinit && bashcompinit

# Git commit helper
function git_commit_m { git commit -m "$*" }

# mkdir + cd
function takedir() { mkdir -p $@ && cd ${@:$#} }

function takeurl() {
  local data thedir
  data="$(mktemp)"
  curl -L "$1" > "$data"
  tar xf "$data"
  thedir="$(tar tf "$data" | head -n 1)"
  rm "$data"
  cd "$thedir"
}

function takegit() {
  git clone "$1"
  cd "$(basename ${1%%.git})"
}

function take() {
  if [[ $1 =~ ^(https?|ftp).*\.(tar\.(gz|bz2|xz)|tgz)$ ]]; then
    takeurl "$1"
  elif [[ $1 =~ ^([A-Za-z0-9]\+@|https?|git|ssh|ftps?|rsync).*\.git/?$ ]]; then
    takegit "$1"
  else
    takedir "$@"
  fi
}

# macOS: copy file to clipboard
function copy_file_to_clipboard() {
  [[ -n "$1" ]] && cat "$1" | pbcopy
}

# AWS SSO login helper
function aws-login() {
  local profile="${1}"
  if [[ -z "$profile" ]]; then
    profile="$(aws configure list-profiles | fzf --prompt='AWS profile: ')"
    [[ -z "$profile" ]] && return 1
  fi
  aws sso login --profile "${profile}" && \
  aws eks update-kubeconfig --profile "${profile}" --name "${profile}" --alias "${profile}"
}

# AWS SSO login + kubeconfig for all clusters
function aws-login-all() {
  local -A LEGACY_CLUSTERS=(
    [infra-eks-dev-1]="eks-cluster-dev"
    [sre-eks-dev-1]="eks-cluster-dev"
    [sre-eks-migration-1]="eks-cluster-dev"
    [sre-eks-staging-1]="eks-cluster-staging-2"
    [sre-eks-production-1]="eks-cluster-prod"
    [sre-eks-gitlab-1]="eks-cluster-prod"
    [sre-eks-intsvc-1]="eks-cluster-prod"
    [p-ew1-dreks]="p-ew1-dreks"
  )

  local SONIC_PROFILES=(
    euw1-pdv-sbx-2
    euw1-pdv-qa-2
    euw1-pdv-qa-3
    euw1-pdv-stg-5
    euw1-pdv-stg-6
    euw1-pdv-prd-5
    euw1-pdv-prd-6
    usw2-pdv-qa-1
    usw2-pdv-stg-1
    usw2-pdv-prd-2
    apse2-pdv-qa-2
    apse2-pdv-stg-2
    apse2-pdv-prd-3
    euw1-plt-stg-2
    euw1-plt-prd-2
    usw2-plt-prd-2
    apse2-plt-prd-1
    euw1-pmt-stg-1
    euw1-pmt-prd-1
    apse2-pmt-stg-1
    apse2-pmt-prd-1
  )

  echo "==> Logging in to AWS SSO (orga portal)..."
  aws sso login --profile orga
  if [[ $? -ne 0 ]]; then
    echo "ERROR: SSO login failed. Aborting."
    return 1
  fi

  local failed=()

  echo ""
  echo "==> Updating kubeconfig for legacy SRE-EKS clusters..."
  for profile cluster_name in ${(kv)LEGACY_CLUSTERS}; do
    echo "    [legacy] profile=${profile} cluster=${cluster_name}"
    aws eks update-kubeconfig --profile "${profile}" --name "${cluster_name}" --alias "${cluster_name}" 2>&1
    [[ $? -ne 0 ]] && failed+=("${profile} (cluster: ${cluster_name})")
  done

  echo ""
  echo "==> Updating kubeconfig for Sonic Runtime (OneEKS) clusters..."
  for profile in "${SONIC_PROFILES[@]}"; do
    echo "    [sonic] profile=${profile}"
    aws eks update-kubeconfig --profile "${profile}" --name "${profile}" --alias "${profile}" 2>&1
    [[ $? -ne 0 ]] && failed+=("${profile}")
  done

  echo ""
  if [[ ${#failed[@]} -eq 0 ]]; then
    echo "==> Done. All kubeconfigs updated successfully."
  else
    echo "==> Done with errors. The following profiles failed:"
    for f in "${failed[@]}"; do echo "    - ${f}"; done
  fi
}

# wizcli completion
complete -o nospace -C wizcli wizcli

# Starship prompt
eval "$(starship init zsh)"

# fzf shell integration
eval "$(fzf --zsh)"

# zsh-autosuggestions
source $(brew --prefix)/share/zsh-autosuggestions/zsh-autosuggestions.zsh

# zsh-syntax-highlighting (must be last)
source $(brew --prefix)/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# gcloud SDK — path added by installer, location varies per machine
[[ -f "$HOME/google-cloud-sdk/path.zsh.inc" ]] && source "$HOME/google-cloud-sdk/path.zsh.inc"
[[ -f "$HOME/google-cloud-sdk/completion.zsh.inc" ]] && source "$HOME/google-cloud-sdk/completion.zsh.inc"

# jetdev
export JD_HOME="${JD_HOME:-$HOME/.jetdev}"
[[ -d "$JD_HOME/bin" ]] && export PATH="$JD_HOME/bin:$PATH"


# jetdev completions
if [[ -x "$JD_HOME/bin/jetdev" || -x "$JD_HOME/bin/jd" ]]; then
	(( $+functions[compdef] )) || { autoload -Uz compinit && compinit }
	[[ -f "$JD_HOME/completions/jetdev.zsh" ]] && source "$JD_HOME/completions/jetdev.zsh"
	[[ -f "$JD_HOME/completions/jd.zsh" ]] && source "$JD_HOME/completions/jd.zsh"
fi
# >>> jetdev lumen >>>
export PLANNER_KEY="sk-bYzuIu0ab5A0dYuX8kjS6Q"
export EXECUTOR_KEY="sk-FuxHLRQxyfuzIOPOVKSiUg"
export PLAYGROUND_KEY="sk-lL5143PHGQ7Jv9c1QYHIPg"
# <<< jetdev lumen <<<
