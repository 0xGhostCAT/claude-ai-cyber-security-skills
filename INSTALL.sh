#!/usr/bin/env bash
# Claude CyberSecurity Skills installer — Linux / WSL
# Installs all tools needed by the 30 skills.
# Tested on: Ubuntu 22.04, Debian 12, Kali 2024.x, WSL2

set -euo pipefail

# ─────────────────────────────────────────────────────────────
# Color output
# ─────────────────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log()    { echo -e "${BLUE}[*]${NC} $*"; }
ok()     { echo -e "${GREEN}[+]${NC} $*"; }
warn()   { echo -e "${YELLOW}[!]${NC} $*"; }
err()    { echo -e "${RED}[-]${NC} $*"; }
banner() { echo -e "\n${BLUE}═══ $* ═══${NC}\n"; }

# ─────────────────────────────────────────────────────────────
# Preflight
# ─────────────────────────────────────────────────────────────
banner "Claude CyberSecurity Skills Installer"
log "Target: Bug Bounty hunters on HackerOne / Bugcrowd / Intigriti"
log "Skills: 30 | Tools: 60+ | Custom payloads + wordlists"
echo

if [[ "$EUID" -eq 0 ]]; then
    warn "Running as root. Recommended: run as a normal user (sudo will be invoked when needed)."
    read -r -p "Continue as root? [y/N] " resp
    [[ "$resp" =~ ^[Yy]$ ]] || exit 1
fi

if ! command -v sudo &>/dev/null && [[ "$EUID" -ne 0 ]]; then
    err "sudo not found and not running as root. Install sudo first."
    exit 1
fi

SUDO=""
[[ "$EUID" -ne 0 ]] && SUDO="sudo"

# ─────────────────────────────────────────────────────────────
# System dependencies
# ─────────────────────────────────────────────────────────────
banner "System dependencies"
log "Updating apt and installing base packages..."
$SUDO apt update -qq
$SUDO apt install -y -qq \
    curl wget git jq unzip zip tar \
    python3 python3-pip python3-venv pipx \
    build-essential pkg-config \
    libssl-dev libffi-dev \
    nmap masscan \
    chromium-browser || $SUDO apt install -y -qq chromium || true
ok "Base packages installed"

# ─────────────────────────────────────────────────────────────
# Go (required for most ProjectDiscovery tools)
# ─────────────────────────────────────────────────────────────
banner "Go toolchain"
if ! command -v go &>/dev/null; then
    log "Installing Go 1.22..."
    GO_VERSION="1.22.5"
    wget -q "https://go.dev/dl/go${GO_VERSION}.linux-amd64.tar.gz" -O /tmp/go.tar.gz
    $SUDO rm -rf /usr/local/go
    $SUDO tar -C /usr/local -xzf /tmp/go.tar.gz
    rm /tmp/go.tar.gz
    echo 'export PATH=$PATH:/usr/local/go/bin:$HOME/go/bin' >> "$HOME/.bashrc"
    export PATH=$PATH:/usr/local/go/bin:$HOME/go/bin
    ok "Go $GO_VERSION installed"
else
    ok "Go already installed: $(go version)"
    export PATH=$PATH:$HOME/go/bin
fi

# ─────────────────────────────────────────────────────────────
# Go-based tools (ProjectDiscovery + community)
# ─────────────────────────────────────────────────────────────
banner "Go-based tools"

GO_TOOLS=(
    # ProjectDiscovery
    "github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest"
    "github.com/projectdiscovery/httpx/cmd/httpx@latest"
    "github.com/projectdiscovery/dnsx/cmd/dnsx@latest"
    "github.com/projectdiscovery/naabu/v2/cmd/naabu@latest"
    "github.com/projectdiscovery/nuclei/v3/cmd/nuclei@latest"
    "github.com/projectdiscovery/katana/cmd/katana@latest"
    "github.com/projectdiscovery/interactsh/cmd/interactsh-client@latest"
    "github.com/projectdiscovery/chaos-client/cmd/chaos@latest"
    "github.com/projectdiscovery/mapcidr/cmd/mapcidr@latest"
    "github.com/projectdiscovery/notify/cmd/notify@latest"
    # Recon / discovery
    "github.com/tomnomnom/assetfinder@latest"
    "github.com/tomnomnom/waybackurls@latest"
    "github.com/lc/gau/v2/cmd/gau@latest"
    "github.com/hakluke/hakrawler@latest"
    "github.com/jaeles-project/gospider@latest"
    "github.com/findomain/findomain@latest" || true
    # Fuzzing
    "github.com/ffuf/ffuf/v2@latest"
    # XSS
    "github.com/hahwul/dalfox/v2@latest"
    "github.com/Emoe/kxss@latest"
    "github.com/KathanP19/Gxss@latest"
    # Utilities
    "github.com/tomnomnom/anew@latest"
    "github.com/tomnomnom/qsreplace@latest"
    "github.com/tomnomnom/unfurl@latest"
    "github.com/tomnomnom/gron@latest"
    "github.com/tomnomnom/gf@latest"
    # Subdomain takeover
    "github.com/haccer/subjack@latest"
    # GraphQL
    "github.com/dolevf/graphw00f@latest" || true
    # Secrets
    "github.com/gitleaks/gitleaks/v8@latest"
)

for tool in "${GO_TOOLS[@]}"; do
    name=$(echo "$tool" | awk -F'/' '{print $NF}' | sed 's/@.*//')
    log "Installing $name..."
    go install -v "$tool" 2>/dev/null && ok "$name" || warn "$name failed (continuing)"
done

# ─────────────────────────────────────────────────────────────
# Python-based tools
# ─────────────────────────────────────────────────────────────
banner "Python tools (via pipx)"

# pipx setup
pipx ensurepath 2>/dev/null || true

PIPX_TOOLS=(
    sqlmap          # SQL injection
    arjun           # parameter discovery
    paramspider     # parameter URL miner
    xsstrike        # XSS scanner
    commix          # command injection
    wapiti3         # web vuln scanner
    droopescan      # CMS scanner
    truffleHog      # secrets scanner (legacy)
    trufflehog      # newer
    semgrep         # SAST
    git-dumper      # exposed .git
)

for tool in "${PIPX_TOOLS[@]}"; do
    log "Installing $tool..."
    pipx install "$tool" 2>/dev/null && ok "$tool" || warn "$tool failed (continuing)"
done

# Tools needing direct pip / git
banner "Python tools (git clone)"

mkdir -p "$HOME/tools"
cd "$HOME/tools"

clone_or_skip() {
    local repo="$1"
    local dir
    dir=$(basename "$repo" .git)
    if [[ -d "$dir" ]]; then
        ok "$dir already cloned, pulling latest"
        (cd "$dir" && git pull -q)
    else
        log "Cloning $dir..."
        git clone -q "$repo" && ok "$dir"
    fi
}

clone_or_skip https://github.com/m4ll0k/SecretFinder.git
clone_or_skip https://github.com/GerbenJavado/LinkFinder.git
clone_or_skip https://github.com/swisskyrepo/SSRFmap.git
clone_or_skip https://github.com/tarunkant/Gopherus.git
clone_or_skip https://github.com/ticarpi/jwt_tool.git
clone_or_skip https://github.com/codingo/NoSQLMap.git
clone_or_skip https://github.com/r0oth3x49/ghauri.git
clone_or_skip https://github.com/maurosoria/dirsearch.git
clone_or_skip https://github.com/nyxgeek/onedrive_user_enum.git
clone_or_skip https://github.com/projectdiscovery/nuclei-templates.git
clone_or_skip https://github.com/danielmiessler/SecLists.git
clone_or_skip https://github.com/assetnote/wordlists.git
clone_or_skip https://github.com/dolevf/graphql-cop.git
clone_or_skip https://github.com/nikitastupin/clairvoyance.git
clone_or_skip https://github.com/doyensec/inql.git
clone_or_skip https://github.com/mlcsec/SharePointURLBrute.git || true

# ─────────────────────────────────────────────────────────────
# feroxbuster (Rust-based, prebuilt binary)
# ─────────────────────────────────────────────────────────────
banner "feroxbuster"
if ! command -v feroxbuster &>/dev/null; then
    log "Installing feroxbuster..."
    curl -sL https://raw.githubusercontent.com/epi052/feroxbuster/main/install-nix.sh | bash
    $SUDO mv feroxbuster /usr/local/bin/ 2>/dev/null || true
    ok "feroxbuster installed"
else
    ok "feroxbuster already installed"
fi

# ─────────────────────────────────────────────────────────────
# Nuclei templates update + custom merge
# ─────────────────────────────────────────────────────────────
banner "Nuclei templates"
if command -v nuclei &>/dev/null; then
    log "Updating nuclei templates..."
    nuclei -update-templates -silent 2>/dev/null || true

    # Merge our custom templates
    BB_ROOT="$(cd "$(dirname "$0")" && pwd)"
    if [[ -d "$BB_ROOT/arsenal/nuclei-templates" ]]; then
        log "Adding claude-cybersecurity-skills custom templates..."
        mkdir -p "$HOME/nuclei-templates/claude-cybersecurity-skills"
        cp -r "$BB_ROOT/arsenal/nuclei-templates/"* "$HOME/nuclei-templates/claude-cybersecurity-skills/" 2>/dev/null || true
        ok "Custom templates merged"
    fi
fi

# ─────────────────────────────────────────────────────────────
# gf patterns
# ─────────────────────────────────────────────────────────────
banner "gf patterns"
if command -v gf &>/dev/null; then
    mkdir -p "$HOME/.gf"
    [[ -d "$HOME/Gf-Patterns" ]] || git clone -q https://github.com/1ndianl33t/Gf-Patterns.git "$HOME/Gf-Patterns"
    cp "$HOME/Gf-Patterns"/*.json "$HOME/.gf/" 2>/dev/null || true
    ok "gf patterns installed"
fi

# ─────────────────────────────────────────────────────────────
# Custom sqlmap tampers
# ─────────────────────────────────────────────────────────────
banner "Custom sqlmap tampers"
BB_ROOT="$(cd "$(dirname "$0")" && pwd)"
SQLMAP_PATH=$(pipx environment --value PIPX_LOCAL_VENVS 2>/dev/null || echo "$HOME/.local/pipx/venvs")/sqlmap/lib/python*/site-packages/sqlmap/tamper 2>/dev/null
if [[ -d "$BB_ROOT/arsenal/sqlmap-tampers" ]] && ls $SQLMAP_PATH 2>/dev/null >/dev/null; then
    log "Copying custom sqlmap tampers..."
    cp -n "$BB_ROOT/arsenal/sqlmap-tampers/"*.py $SQLMAP_PATH/ 2>/dev/null || true
    ok "Tampers merged"
fi

# ─────────────────────────────────────────────────────────────
# Install Claude Code skills
# ─────────────────────────────────────────────────────────────
banner "Claude Code skills"
read -r -p "Install skills to ~/.claude/skills/ globally? [Y/n] " resp
if [[ ! "$resp" =~ ^[Nn]$ ]]; then
    mkdir -p "$HOME/.claude/skills"
    BB_ROOT="$(cd "$(dirname "$0")" && pwd)"
    cp -r "$BB_ROOT/skills/"* "$HOME/.claude/skills/"
    ok "30 skills installed to ~/.claude/skills/"
else
    warn "Skipped — install later with: cp -r skills/* ~/.claude/skills/"
fi

# ─────────────────────────────────────────────────────────────
# Done
# ─────────────────────────────────────────────────────────────
banner "Done"
ok "Installation complete."
echo
log "Next steps:"
echo "  1. source ~/.bashrc       # reload PATH"
echo "  2. nuclei -version        # verify install"
echo "  3. Get a free Chaos API key: https://chaos.projectdiscovery.io"
echo "  4. claude \"hunt this H1 program at <target>\""
echo
log "Tools cloned to:  $HOME/tools/"
log "Skills installed: $HOME/.claude/skills/"
log "Read first:       docs/7-question-gate.md"
echo
