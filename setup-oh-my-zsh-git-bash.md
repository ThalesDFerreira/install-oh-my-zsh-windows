# Configurar Oh My Zsh + Powerlevel10k no Git Bash (Windows)

Guia completo e reproduzível para deixar o **Git Bash** (e o **Windows Terminal** / **VS Code**)
rodando **zsh + Oh My Zsh + Powerlevel10k**, com performance otimizada e visual com ícones.

> **Ambiente alvo:** Windows 10/11 com **Git for Windows** instalado.
> O Git for Windows já traz o `zsh` em `C:\Program Files\Git\usr\bin\zsh.exe` (zsh 5.9, runtime MSYS2/cygwin).
> Tudo aqui roda **sem privilégio de administrador**, exceto a instalação da fonte para toda a máquina (1 passo opcional).

---

## Dois jeitos de usar este guia

| Modo | Como | Cobre |
|---|---|---|
| **🚀 Automático** | `bash install-oh-my-zsh-git-bash.sh` (no Git Bash) | Passos **2 a 7**. Idempotente; faz backup de `.bashrc`/`.bash_profile`/`.zshrc` antigos. |
| **🔧 Manual** | Seguir os passos abaixo, um a um | Tudo, com explicação de cada decisão |

O **script `install-oh-my-zsh-git-bash.sh`** (ao lado deste arquivo) executa os passos 2–7 sozinho.
Depois dele, falta só o **passo 8** (config dos terminais — edita JSON, melhor fazer à mão).
Use o modo manual quando quiser entender o porquê de cada coisa, ajustar algo, ou resolver um problema.

> Mesmo usando o script, vale ler o **passo 8** e a **[Solução de problemas](#11-solução-de-problemas)**.

---

## Índice

0. [Dois jeitos de usar este guia](#dois-jeitos-de-usar-este-guia) — automático (script) vs. manual
1. [Pré-requisitos](#1-pré-requisitos)
2. [Instalar Oh My Zsh](#2-instalar-oh-my-zsh)
3. [Instalar plugins externos](#3-instalar-plugins-externos)
4. [Instalar o tema Powerlevel10k](#4-instalar-o-tema-powerlevel10k)
5. [Instalar a fonte MesloLGS NF](#5-instalar-a-fonte-meslolgs-nf)
6. [Fazer o Git Bash abrir o zsh automaticamente](#6-fazer-o-git-bash-abrir-o-zsh-automaticamente)
7. [O arquivo `.zshrc`](#7-o-arquivo-zshrc)
8. [Configurar os terminais (fonte)](#8-configurar-os-terminais-fonte)
9. [Otimizações de performance (o que e por quê)](#9-otimizações-de-performance-o-que-e-por-quê)
10. [Recursos / atalhos disponíveis](#10-recursos--atalhos-disponíveis)
11. [Solução de problemas](#11-solução-de-problemas)
12. [Checklist final](#12-checklist-final)

---

## 1. Pré-requisitos

| Requisito | Como obter |
|---|---|
| **Git for Windows** | https://git-scm.com/download/win (já inclui `zsh`, `bash`, `curl`, `git`) |
| **Acesso à internet** | Para clonar OMZ/plugins/tema do GitHub e baixar a fonte |
| **Windows Terminal** *(opcional)* | Microsoft Store — recomendado para o melhor visual |
| **VS Code** *(opcional)* | Se for usar o terminal integrado |

Confirme que o zsh existe (abra o **Git Bash** e rode):

```bash
command -v zsh && zsh --version
# esperado: /usr/bin/zsh  e  zsh 5.9 ...
```

---

## 2. Instalar Oh My Zsh

No **Git Bash**:

```bash
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
```

> O `--unattended` evita que o instalador troque seu shell automaticamente (faremos isso de forma controlada no passo 6).

Isso cria `~/.oh-my-zsh` e um `~/.zshrc` inicial (vamos substituí-lo no passo 7).

---

## 3. Instalar plugins externos

Três plugins não vêm no OMZ e precisam ser clonados em `custom/plugins`:

```bash
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions      "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
git clone --depth=1 https://github.com/zsh-users/zsh-completions           "$ZSH_CUSTOM/plugins/zsh-completions"
git clone --depth=1 https://github.com/zsh-users/zsh-syntax-highlighting   "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
```

Os demais plugins (`git`, `extract`, `colored-man-pages`, `sudo`, `copypath`, `copyfile`,
`copybuffer`, `dirhistory`, `web-search`, `z`, `history-substring-search`) **já vêm** no OMZ.

---

## 4. Instalar o tema Powerlevel10k

```bash
git clone --depth=1 https://github.com/romkatv/powerlevel10k "$HOME/.oh-my-zsh/custom/themes/powerlevel10k"
```

Na primeira vez que o zsh abrir com o tema, o assistente `p10k configure` aparece.
Você pode rodá-lo a qualquer momento para mudar o visual (estilos: lean / classic / rainbow).
Para já começar com um visual pronto (estilo *rainbow*):

```bash
cp "$HOME/.oh-my-zsh/custom/themes/powerlevel10k/config/p10k-rainbow.zsh" "$HOME/.p10k.zsh"
```

> Depois de copiar, ajuste no `~/.p10k.zsh` a linha do instant prompt para **quiet**
> (evita avisos quando o OMZ imprime algo no carregamento):
> `typeset -g POWERLEVEL9K_INSTANT_PROMPT=quiet`

---

## 5. Instalar a fonte MesloLGS NF

O Powerlevel10k usa ícones (Nerd Font). Sem ela, o prompt aparece com **quadradinhos**.

### 5.1 Baixar as 4 variantes (no Git Bash)

```bash
mkdir -p ~/meslo-fonts && cd ~/meslo-fonts
base="https://github.com/romkatv/powerlevel10k-media/raw/master"
for f in "MesloLGS NF Regular" "MesloLGS NF Bold" "MesloLGS NF Italic" "MesloLGS NF Bold Italic"; do
  curl -fsSL -o "$f.ttf" "$base/${f// /%20}.ttf"
done
ls -la ~/meslo-fonts
```

### 5.2 Instalar a fonte

**Opção A — só para o seu usuário (sem admin):** clique com o botão direito em cada `.ttf`
→ **Instalar**. (Ou *Instalar para todos os usuários* se tiver admin.)

**Opção B — para toda a máquina (recomendado, precisa de admin):**
necessário se o seu terminal abre **como administrador** (perfil com `"elevate": true`),
pois o contexto admin **não enxerga** fontes instaladas só no usuário.
Abra o **PowerShell** e rode (vai pedir confirmação do UAC):

```powershell
$src = "$env:USERPROFILE\meslo-fonts"   # ajuste se baixou em outro lugar
$ps = @'
$ErrorActionPreference="Stop"
$src = "SRC_PLACEHOLDER"
$win = "$env:WINDIR\Fonts"
$reg = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts"
$map = @{
  "MesloLGS NF Regular.ttf"     = "MesloLGS NF Regular (TrueType)"
  "MesloLGS NF Bold.ttf"        = "MesloLGS NF Bold (TrueType)"
  "MesloLGS NF Italic.ttf"      = "MesloLGS NF Italic (TrueType)"
  "MesloLGS NF Bold Italic.ttf" = "MesloLGS NF Bold Italic (TrueType)"
}
foreach ($f in $map.Keys) {
  Copy-Item -LiteralPath (Join-Path $src $f) -Destination (Join-Path $win $f) -Force
  New-ItemProperty -Path $reg -Name $map[$f] -Value $f -PropertyType String -Force | Out-Null
}
'@.Replace("SRC_PLACEHOLDER", $src)
$tmp = "$env:TEMP\install-meslo.ps1"; $ps | Set-Content -Encoding UTF8 $tmp
Start-Process powershell -Verb RunAs -Wait -ArgumentList '-NoProfile','-ExecutionPolicy','Bypass','-File',$tmp
Remove-Item $tmp
Get-ChildItem "$env:WINDIR\Fonts" -Filter "MesloLGS*" | Select-Object Name
```

> Depois de instalar a fonte, **feche e reabra** o terminal — ele só relê a lista de fontes ao reiniciar.

---

## 6. Fazer o Git Bash abrir o zsh automaticamente

O Git Bash sempre inicia em **bash**. Para cair direto no zsh, fazemos o bash dar `exec zsh`
nas sessões **interativas**.

### `~/.bash_profile`

```bash
if [[ -f "$HOME/.bashrc" ]]; then
  . "$HOME/.bashrc"
fi
```

### `~/.bashrc`

```bash
# Start zsh automatically for interactive Git Bash sessions.
if [[ $- == *i* ]] && [[ -z "${KEEP_BASH:-}" ]] && [[ -z "${ZSH_VERSION:-}" ]] && [[ -z "${BASH_EXECUTION_STRING:-}" ]] && command -v zsh >/dev/null 2>&1; then
  export SHELL="$(command -v zsh)"
  exec zsh
fi
```

> **Escape hatch:** para abrir um bash puro quando precisar: `KEEP_BASH=1 bash`.
> O guard ignora chamadas não-interativas (`-c`) graças ao teste de `BASH_EXECUTION_STRING`.

Isso já funciona no **Git Bash (mintty)** e no **Windows Terminal**.
Para o **VS Code**, veja o passo [8.2](#82-vs-code) (a *shell integration* dele exige uma config específica).

---

## 7. O arquivo `.zshrc`

Substitua o `~/.zshrc` por este conteúdo (faça backup do antigo antes:
`cp ~/.zshrc ~/.zshrc.bak`):

```zsh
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
```

---

## 8. Configurar os terminais (fonte)

Para os ícones do Powerlevel10k aparecerem, o **terminal** precisa usar a fonte `MesloLGS NF`.

### 8.1 Windows Terminal

Edite `settings.json` (Ctrl+, → "Abrir arquivo JSON") e dentro de `profiles.defaults`
adicione a fonte (vale para todos os perfis):

```jsonc
"profiles": {
  "defaults": {
    "font": { "face": "MesloLGS NF" }
  }
}
```

O perfil "Git Bash" do Windows Terminal já lança `bash --login -i`, então o `exec zsh`
do passo 6 funciona automaticamente.

### 8.2 VS Code

No `settings.json` do usuário (`Ctrl+Shift+P` → "Preferences: Open User Settings (JSON)"):

```jsonc
"terminal.integrated.fontFamily": "MesloLGS NF",
"terminal.integrated.defaultProfile.windows": "Zsh (Git)",
"terminal.integrated.profiles.windows": {
  "Zsh (Git)": {
    "path": "C:\\Program Files\\Git\\bin\\bash.exe",
    "args": ["--login", "-i", "-c", "exec zsh"]
  },
  "Git Bash": {
    "path": "C:\\Program Files\\Git\\bin\\bash.exe",
    "args": ["--login", "-i"]
  }
}
```

> **Por que o VS Code precisa do perfil especial?** A *shell integration* do VS Code
> reescreve os argumentos e remove o `--login`, então o seu `~/.bashrc` não é lido e o
> `exec zsh` nunca roda. O perfil acima força `bash --login -i -c "exec zsh"`: o `bash --login`
> monta o ambiente MSYS corretamente e o `exec zsh` troca para o zsh. O `-c` impede o VS Code
> de bagunçar os argumentos.
>
> ⚠️ **Não** aponte o perfil direto para `zsh.exe`: sem `--login` o ambiente MSYS (PATH) não é
> montado; com `--login` aparecem erros do `git-prompt.sh`. O wrapper via bash é o caminho certo.

---

## 9. Otimizações de performance (o que e por quê)

| Otimização | Onde | Ganho |
|---|---|---|
| **`ZSH_DISABLE_COMPFIX=true`** | `.zshrc` | O maior ganho. Faz o OMZ usar `compinit -u` em vez de `-i`. No cygwin o `-i` audita arquivo-a-arquivo: **10–14s** no 1º terminal do dia → **~0,3s**. |
| **Instant prompt do p10k** | topo do `.zshrc` | O prompt aparece **na hora**; o resto carrega em segundo plano. |
| **Cache do `python3 -m site`** | `.zshrc` | `python3 -m site` custa ~0,5s; cacheamos o resultado por 7 dias. |
| **`typeset -U path`** | `.zshrc` | Remove duplicatas do PATH. |
| **`gitstatusd` (p10k)** | automático | Daemon que calcula status do git rápido (vs. spawnar `git` a cada prompt, lento no cygwin). Baixado no 1º uso. |

### Como medir o startup

```bash
for i in $(seq 1 8); do s=$(date +%s.%N); zsh -i -c exit; e=$(date +%s.%N); \
  awk -v a=$s -v b=$e 'BEGIN{printf "%.2fs\n", b-a}'; done
```

### Como perfilar (achar gargalos)

Adicione `zmodload zsh/zprof` na **primeira** linha do `.zshrc` e `zprof` na última;
abra um terminal e veja o relatório. Remova depois.

---

## 10. Recursos / atalhos disponíveis

| Recurso | Como usar |
|---|---|
| **Autosuggestions** | Sugere comando do histórico em cinza; aceite com `→` ou `End`. |
| **Syntax highlighting** | Comando fica verde se existe, vermelho se não. |
| **history-substring-search** | Digite parte de um comando e use `↑` / `↓`. |
| **`z`** | `z parte-do-nome` pula para um diretório usado com frequência. |
| **`extract`** | `extract arquivo.zip` (ou .tar.gz, .rar, etc.) — descompacta qualquer formato. |
| **`dirhistory`** | `Alt+←` / `Alt+→` navega entre diretórios visitados. |
| **`copypath` / `copyfile`** | Copia o caminho atual / o conteúdo de um arquivo para o clipboard. |
| **`copybuffer`** | `Ctrl+O` copia a linha de comando atual. |
| **`sudo`** | `ESC` `ESC` adiciona `sudo` ao começo do comando anterior. |
| **`web-search`** | `google termo`, `ddg termo`, `bing termo`. |
| **`reload`** | alias para `exec zsh` (recarrega a config). |

---

## 11. Solução de problemas

### Prompt com quadradinhos / símbolos quebrados
A fonte não foi aplicada. Confirme `MesloLGS NF` no terminal (passo 8) e **reinicie** o terminal.
No Windows Terminal, se ele abre como admin (`"elevate": true`), instale a fonte
**para toda a máquina** (passo 5.2 opção B).

### Windows Terminal: "Não é possível localizar as seguintes fontes: MesloLGS NF"
Mesmo motivo acima — terminal elevado não vê fonte de usuário. Use o passo 5.2 opção B.

### VS Code abre no bash, não no zsh
Configure o perfil `Zsh (Git)` e defina como padrão (passo 8.2). Recarregue a janela
(`Ctrl+Shift+P` → "Reload Window").

### Erro vermelho `gitstatus failed to initialize`
Raro, mas se acontecer no terminal real, desative o daemon e use o fallback `vcs_info`:
```bash
echo 'POWERLEVEL9K_DISABLE_GITSTATUS=true' >> ~/.p10k.zsh && exec zsh
```

### Startup voltou a ficar lento (10s+)
Confirme que `ZSH_DISABLE_COMPFIX=true` está no `.zshrc` **antes** de `source oh-my-zsh.sh`.
Apague dumps antigos e deixe regenerar: `rm -f ~/.zcompdump*` e abra um terminal novo
(o primeiro reconstrói o dump — depois fica rápido).

### Quero mudar o visual do prompt
Rode `p10k configure` (assistente interativo) ou edite `~/.p10k.zsh`.

---

## 12. Checklist final

- [ ] `git --version` e `zsh --version` funcionam no Git Bash
- [ ] `~/.oh-my-zsh` existe (Oh My Zsh instalado)
- [ ] 3 plugins clonados em `~/.oh-my-zsh/custom/plugins/`
- [ ] Powerlevel10k clonado em `~/.oh-my-zsh/custom/themes/powerlevel10k`
- [ ] Fonte `MesloLGS NF` instalada (usuário ou máquina) e configurada no terminal
- [ ] `~/.bash_profile` e `~/.bashrc` com o `exec zsh`
- [ ] `~/.zshrc` substituído (passo 7) — com `ZSH_DISABLE_COMPFIX=true`
- [ ] `~/.p10k.zsh` presente (ou rodar `p10k configure`)
- [ ] VS Code com perfil `Zsh (Git)` (se usar VS Code)
- [ ] Abrir um terminal novo → cai no zsh com prompt bonito e rápido ✅

---

### Comandos de manutenção

```bash
# Atualizar Oh My Zsh
omz update            # ou: git -C ~/.oh-my-zsh pull

# Atualizar plugins externos e o tema
for d in zsh-autosuggestions zsh-completions zsh-syntax-highlighting; do
  git -C ~/.oh-my-zsh/custom/plugins/$d pull
done
git -C ~/.oh-my-zsh/custom/themes/powerlevel10k pull
```
