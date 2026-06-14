#!/usr/bin/env bash
# ============================================================================
#  install-oh-my-zsh-git-bash.sh
#  Instalador "tudo em um" — automatiza os passos 2-7 do guia
#  setup-oh-my-zsh-git-bash.md:
#    2) Oh My Zsh
#    3) Plugins externos (autosuggestions, completions, syntax-highlighting)
#    4) Tema Powerlevel10k (+ config rainbow)
#    5) Fonte MesloLGS NF (download + instalação para o USUÁRIO, sem admin)
#    6) ~/.bash_profile e ~/.bashrc (exec zsh nas sessões interativas)
#    7) ~/.zshrc otimizado
#
#  Uso (no Git Bash):  bash install-oh-my-zsh-git-bash.sh
#  É idempotente: pode rodar de novo com segurança (atualiza o que já existe).
#  Faz BACKUP (.bak-AAAAMMDD-HHMMSS) de qualquer .bashrc/.bash_profile/.zshrc
#  existente antes de sobrescrever.
#
#  NÃO cobre (faça manualmente, ver o .md):
#    - passo 8: fonte no terminal + perfil do VS Code (edita JSON dos terminais)
#    - fonte para TODA a máquina (precisa de admin/PowerShell — ver passo 5.2-B)
# ============================================================================

set -euo pipefail

# --- cores p/ log -----------------------------------------------------------
if [[ -t 1 ]]; then G=$'\e[32m'; Y=$'\e[33m'; R=$'\e[31m'; B=$'\e[1m'; N=$'\e[0m'; else G= Y= R= B= N=; fi
info() { printf '%s\n' "${B}${G}==>${N} $*"; }
warn() { printf '%s\n' "${B}${Y}!!${N} $*"; }
die()  { printf '%s\n' "${B}${R}xx${N} $*" >&2; exit 1; }

# --- pré-checagens ----------------------------------------------------------
command -v git  >/dev/null 2>&1 || die "git não encontrado. Instale o Git for Windows."
command -v curl >/dev/null 2>&1 || die "curl não encontrado."
command -v zsh  >/dev/null 2>&1 || die "zsh não encontrado (esperado em /usr/bin/zsh do Git for Windows)."
info "git $(git --version | awk '{print $3}')  |  $(zsh --version)"

ZSH_DIR="$HOME/.oh-my-zsh"
ZSH_CUSTOM="${ZSH_CUSTOM:-$ZSH_DIR/custom}"

# helper: faz backup de um arquivo (se existir e tiver conteúdo) antes de sobrescrever
backup_file() {
  local f="$1"
  if [[ -e "$f" ]]; then
    local bak="$f.bak-$(date +%Y%m%d-%H%M%S)"
    cp -f "$f" "$bak"
    warn "backup: $(basename "$f") -> $(basename "$bak")"
  fi
}

# helper: clona se não existir, senão atualiza
clone_or_pull() {
  local repo="$1" dest="$2"
  if [[ -d "$dest/.git" ]]; then
    info "atualizando $(basename "$dest")"
    git -C "$dest" pull --ff-only --quiet || warn "pull falhou em $dest (seguindo)"
  else
    info "clonando $(basename "$dest")"
    git clone --depth=1 --quiet "$repo" "$dest"
  fi
}

# ============================================================================
#  2) Oh My Zsh
# ============================================================================
if [[ -d "$ZSH_DIR" ]]; then
  info "Oh My Zsh já instalado em $ZSH_DIR"
else
  info "instalando Oh My Zsh (unattended)"
  RUNZSH=no KEEP_ZSHRC=yes CHSH=no \
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
fi

# ============================================================================
#  3) Plugins externos
# ============================================================================
clone_or_pull https://github.com/zsh-users/zsh-autosuggestions     "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
clone_or_pull https://github.com/zsh-users/zsh-completions          "$ZSH_CUSTOM/plugins/zsh-completions"
clone_or_pull https://github.com/zsh-users/zsh-syntax-highlighting  "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"

# ============================================================================
#  4) Powerlevel10k
# ============================================================================
clone_or_pull https://github.com/romkatv/powerlevel10k "$ZSH_CUSTOM/themes/powerlevel10k"

if [[ -f "$HOME/.p10k.zsh" ]]; then
  info "~/.p10k.zsh já existe (mantido). Rode 'p10k configure' p/ reconfigurar."
else
  info "criando ~/.p10k.zsh (template rainbow, instant prompt = quiet)"
  cp "$ZSH_CUSTOM/themes/powerlevel10k/config/p10k-rainbow.zsh" "$HOME/.p10k.zsh"
  # instant prompt quiet (evita avisos quando o OMZ imprime algo)
  sed -i 's/POWERLEVEL9K_INSTANT_PROMPT=verbose/POWERLEVEL9K_INSTANT_PROMPT=quiet/' "$HOME/.p10k.zsh" 2>/dev/null || true
fi

# ============================================================================
#  5) Fonte MesloLGS NF (instalação para o USUÁRIO, sem admin)
# ============================================================================
info "baixando MesloLGS NF"
TMP_FONTS="$(mktemp -d)"
trap 'rm -rf "$TMP_FONTS"' EXIT
base="https://github.com/romkatv/powerlevel10k-media/raw/master"
variants=("MesloLGS NF Regular" "MesloLGS NF Bold" "MesloLGS NF Italic" "MesloLGS NF Bold Italic")
for v in "${variants[@]}"; do
  curl -fsSL -o "$TMP_FONTS/$v.ttf" "$base/${v// /%20}.ttf" || die "falha ao baixar $v"
done

# pasta de fontes do usuário (Windows) + registro HKCU
if [[ -n "${LOCALAPPDATA:-}" ]] && command -v reg >/dev/null 2>&1; then
  FONT_WIN_DIR="$LOCALAPPDATA\\Microsoft\\Windows\\Fonts"
  FONT_UNIX_DIR="$(cygpath -u "$LOCALAPPDATA")/Microsoft/Windows/Fonts"
  mkdir -p "$FONT_UNIX_DIR"
  reg_key='HKCU\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts'
  for v in "${variants[@]}"; do
    cp -f "$TMP_FONTS/$v.ttf" "$FONT_UNIX_DIR/$v.ttf"
    reg add "$reg_key" /v "$v (TrueType)" /t REG_SZ /d "$FONT_WIN_DIR\\$v.ttf" /f >/dev/null
    info "fonte registrada: $v"
  done
  info "MesloLGS NF instalada para o usuário."
  warn "Se o seu terminal abre COMO ADMIN, instale para a máquina toda (passo 5.2-B do .md)."
else
  # fallback: deixa os .ttf na Área de Trabalho p/ instalar manualmente
  DEST="$HOME/Desktop/MesloLGS-NF"
  mkdir -p "$DEST" && cp -f "$TMP_FONTS"/*.ttf "$DEST/"
  warn "Não consegui registrar a fonte automaticamente."
  warn "Os .ttf estão em: $DEST — clique com o direito em cada um → Instalar."
fi

# ============================================================================
#  6) ~/.bash_profile e ~/.bashrc  (exec zsh nas sessões interativas)
# ============================================================================
info "configurando ~/.bash_profile e ~/.bashrc (exec zsh)"

backup_file "$HOME/.bash_profile"
cat > "$HOME/.bash_profile" <<'EOF'
if [[ -f "$HOME/.bashrc" ]]; then
  . "$HOME/.bashrc"
fi
EOF

backup_file "$HOME/.bashrc"
cat > "$HOME/.bashrc" <<'EOF'
# Start zsh automatically for interactive Git Bash sessions.
if [[ $- == *i* ]] && [[ -z "${KEEP_BASH:-}" ]] && [[ -z "${ZSH_VERSION:-}" ]] && [[ -z "${BASH_EXECUTION_STRING:-}" ]] && command -v zsh >/dev/null 2>&1; then
  export SHELL="$(command -v zsh)"
  exec zsh
fi
EOF

# ============================================================================
#  7) ~/.zshrc otimizado
# ============================================================================
info "escrevendo ~/.zshrc otimizado"
backup_file "$HOME/.zshrc"
cat > "$HOME/.zshrc" <<'EOF'
# ============================================================================
#  .zshrc — Oh My Zsh sobre Git Bash (Windows / zsh-cygwin)
# ============================================================================

# --- Powerlevel10k instant prompt (mantém perto do topo) --------------------
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

export ZSH="$HOME/.oh-my-zsh"

# --- PATH (sem duplicatas) --------------------------------------------------
typeset -U path PATH
path=(
  /usr/local/bin
  /usr/bin
  /bin
  "$HOME/bin"
  "$HOME/.local/bin"
  $path
)

export SHELL="$(command -v zsh)"

# --- Python user-base no PATH (cacheado: economiza ~0.5s por abertura) ------
if command -v python3 >/dev/null 2>&1; then
  _pyb_cache="$HOME/.cache/zsh/py-user-base"
  if [[ ! -f "$_pyb_cache" || -n "$_pyb_cache"(#qN.md+7) ]]; then
    mkdir -p "${_pyb_cache:h}"
    python3 -m site --user-base 2>/dev/null > "$_pyb_cache"
  fi
  user_base="$(< "$_pyb_cache")"
  [[ -n "$user_base" && -d "$user_base/bin" ]] && path=("$user_base/bin" $path)
  unset user_base _pyb_cache
fi

# ============================================================================
#  PERFORMANCE: compinit rápido
#  No cygwin/MSYS o "compinit -i" faz auditoria de segurança arquivo-a-arquivo
#  e custa 10-14s no primeiro terminal do dia. ZSH_DISABLE_COMPFIX=true faz o
#  OMZ usar "compinit -u" (confia no dump) -> cai para ~0.7s.
# ============================================================================
ZSH_DISABLE_COMPFIX=true

# --- Tema -------------------------------------------------------------------
ZSH_THEME="powerlevel10k/powerlevel10k"

# --- Comportamento do OMZ ---------------------------------------------------
COMPLETION_WAITING_DOTS="true"
zstyle ':omz:update' mode reminder

# --- Plugins (a ORDEM importa!) ---------------------------------------------
#  syntax-highlighting penúltimo; history-substring-search por último.
plugins=(
  git
  extract                   # `extract arquivo.zip/tar/gz/...`
  colored-man-pages
  sudo                      # ESC ESC adiciona sudo ao comando anterior
  copypath                  # copia o caminho atual p/ clipboard
  copyfile                  # copia o conteúdo de um arquivo p/ clipboard
  copybuffer                # Ctrl+O copia a linha de comando atual
  dirhistory                # Alt+Setas navega histórico de diretórios
  web-search                # `google termo`, `ddg termo`, ...
  z                         # `z parte-do-nome` pula p/ diretórios frequentes
  zsh-completions
  zsh-autosuggestions
  zsh-syntax-highlighting
  history-substring-search
)

source "$ZSH/oh-my-zsh.sh"

# ============================================================================
#  Histórico (rico e compartilhado entre abas)
# ============================================================================
HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000
setopt EXTENDED_HISTORY
setopt SHARE_HISTORY
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS
setopt HIST_VERIFY
setopt INC_APPEND_HISTORY

# ============================================================================
#  Edição de linha
# ============================================================================
bindkey -e
bindkey '^[[A' history-substring-search-up
bindkey '^[[B' history-substring-search-down
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
ZSH_AUTOSUGGEST_MANUAL_REBIND=1

# ============================================================================
#  Aliases
# ============================================================================
alias ll='ls -lah'
alias la='ls -A'
alias ..='cd ..'
alias ...='cd ../..'
alias reload='exec zsh'
alias zshrc='${EDITOR:-nano} ~/.zshrc'

# ============================================================================
#  Powerlevel10k: carrega a configuração do prompt (`p10k configure` p/ mudar)
# ============================================================================
[[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh
EOF

# valida a sintaxe do .zshrc recém-escrito
if zsh -n "$HOME/.zshrc" 2>/dev/null; then
  info "~/.zshrc válido (sintaxe OK)"
else
  warn "~/.zshrc foi escrito mas a checagem de sintaxe acusou algo — revise."
fi

# ============================================================================
#  Fim
# ============================================================================
echo
info "${B}Concluído (passos 2-7).${N}"
cat <<EOF

Falta só o passo 8 (config dos terminais — edita JSON, ver o .md):
  - Windows Terminal: profiles.defaults.font.face = "MesloLGS NF"
  - VS Code: terminal.integrated.fontFamily = "MesloLGS NF"
            + perfil "Zsh (Git)" (bash --login -i -c "exec zsh") como padrão

Backups dos seus arquivos antigos (se havia) ficaram como *.bak-AAAAMMDD-HHMMSS.
Agora feche e reabra o terminal. Na 1ª vez o p10k pode rodar 'p10k configure'.
EOF
