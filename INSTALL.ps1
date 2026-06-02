# Claude CyberSecurity Skills installer — Windows (PowerShell)
# Installs Go-based and Python-based bug bounty tools natively on Windows.
# Recommended: use WSL2 + INSTALL.sh for the full arsenal.

#Requires -Version 5.1

$ErrorActionPreference = 'Continue'

# ─────────────────────────────────────────────────────────────
# Helpers
# ─────────────────────────────────────────────────────────────
function Log($msg)    { Write-Host "[*] $msg" -ForegroundColor Blue }
function Ok($msg)     { Write-Host "[+] $msg" -ForegroundColor Green }
function Warn($msg)   { Write-Host "[!] $msg" -ForegroundColor Yellow }
function Err($msg)    { Write-Host "[-] $msg" -ForegroundColor Red }
function Banner($msg) { Write-Host "`n═══ $msg ═══`n" -ForegroundColor Cyan }

# ─────────────────────────────────────────────────────────────
# Preflight
# ─────────────────────────────────────────────────────────────
Banner "Claude CyberSecurity Skills Installer (Windows)"
Log "Target: Bug Bounty hunters on HackerOne / Bugcrowd / Intigriti"
Log "Skills: 30 | Tools: 60+ | Custom payloads + wordlists"
Write-Host ""

Warn "Note: Several tools (sqlmap-tampers, MobSF, some Python libs) work better in WSL2."
Warn "For the full experience: wsl --install Ubuntu  →  cd to repo  →  ./INSTALL.sh"
Write-Host ""

$resp = Read-Host "Continue with Windows-native install? [Y/n]"
if ($resp -match '^[Nn]$') { exit 0 }

# ─────────────────────────────────────────────────────────────
# Check for package managers
# ─────────────────────────────────────────────────────────────
Banner "Checking package managers"

$hasChoco  = (Get-Command choco  -ErrorAction SilentlyContinue) -ne $null
$hasScoop  = (Get-Command scoop  -ErrorAction SilentlyContinue) -ne $null
$hasWinget = (Get-Command winget -ErrorAction SilentlyContinue) -ne $null

if ($hasChoco)  { Ok "Chocolatey detected" }
if ($hasScoop)  { Ok "Scoop detected" }
if ($hasWinget) { Ok "winget detected" }

if (-not ($hasChoco -or $hasScoop -or $hasWinget)) {
    Err "No package manager found. Install one:"
    Err "  - Scoop:       iwr -useb get.scoop.sh | iex"
    Err "  - Chocolatey:  see https://chocolatey.org/install"
    Err "  - winget:      ships with modern Windows 10/11"
    exit 1
}

# ─────────────────────────────────────────────────────────────
# Install base: Go, Python, Git
# ─────────────────────────────────────────────────────────────
Banner "Base toolchain (Go, Python, Git)"

if (-not (Get-Command go -ErrorAction SilentlyContinue)) {
    Log "Installing Go..."
    if ($hasScoop) { scoop install go }
    elseif ($hasChoco) { choco install golang -y }
    elseif ($hasWinget) { winget install -e --id GoLang.Go --silent }
    Ok "Go installed"
} else {
    Ok "Go already installed: $(go version)"
}

if (-not (Get-Command python -ErrorAction SilentlyContinue)) {
    Log "Installing Python 3..."
    if ($hasScoop) { scoop install python }
    elseif ($hasChoco) { choco install python -y }
    elseif ($hasWinget) { winget install -e --id Python.Python.3.12 --silent }
    Ok "Python installed"
} else {
    Ok "Python already installed: $(python --version)"
}

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Log "Installing Git..."
    if ($hasScoop) { scoop install git }
    elseif ($hasChoco) { choco install git -y }
    elseif ($hasWinget) { winget install -e --id Git.Git --silent }
    Ok "Git installed"
} else {
    Ok "Git already installed"
}

# ─────────────────────────────────────────────────────────────
# Go-based tools (the BB workhorses)
# ─────────────────────────────────────────────────────────────
Banner "Go-based tools"

$env:Path += ";$env:USERPROFILE\go\bin"

$goTools = @(
    "github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest",
    "github.com/projectdiscovery/httpx/cmd/httpx@latest",
    "github.com/projectdiscovery/dnsx/cmd/dnsx@latest",
    "github.com/projectdiscovery/naabu/v2/cmd/naabu@latest",
    "github.com/projectdiscovery/nuclei/v3/cmd/nuclei@latest",
    "github.com/projectdiscovery/katana/cmd/katana@latest",
    "github.com/projectdiscovery/interactsh/cmd/interactsh-client@latest",
    "github.com/projectdiscovery/chaos-client/cmd/chaos@latest",
    "github.com/tomnomnom/assetfinder@latest",
    "github.com/tomnomnom/waybackurls@latest",
    "github.com/lc/gau/v2/cmd/gau@latest",
    "github.com/hakluke/hakrawler@latest",
    "github.com/ffuf/ffuf/v2@latest",
    "github.com/hahwul/dalfox/v2@latest",
    "github.com/tomnomnom/anew@latest",
    "github.com/tomnomnom/qsreplace@latest",
    "github.com/tomnomnom/unfurl@latest",
    "github.com/tomnomnom/gf@latest",
    "github.com/haccer/subjack@latest"
)

foreach ($tool in $goTools) {
    $name = ($tool -split '/')[-1] -replace '@.*'
    Log "Installing $name..."
    try {
        go install $tool 2>$null
        Ok $name
    } catch {
        Warn "$name failed (continuing)"
    }
}

# ─────────────────────────────────────────────────────────────
# Python-based tools
# ─────────────────────────────────────────────────────────────
Banner "Python tools"

python -m pip install --user --upgrade pip pipx 2>$null
python -m pipx ensurepath 2>$null

$pipxTools = @('sqlmap', 'arjun', 'paramspider', 'xsstrike', 'commix', 'wapiti3', 'semgrep', 'git-dumper', 'trufflehog')

foreach ($tool in $pipxTools) {
    Log "Installing $tool..."
    try {
        python -m pipx install $tool 2>$null
        Ok $tool
    } catch {
        Warn "$tool failed (continuing)"
    }
}

# ─────────────────────────────────────────────────────────────
# Git-cloned tools
# ─────────────────────────────────────────────────────────────
Banner "Git-cloned tools"

$toolsDir = "$env:USERPROFILE\tools"
if (-not (Test-Path $toolsDir)) { New-Item -ItemType Directory -Path $toolsDir | Out-Null }
Set-Location $toolsDir

$repos = @(
    "https://github.com/m4ll0k/SecretFinder.git",
    "https://github.com/GerbenJavado/LinkFinder.git",
    "https://github.com/swisskyrepo/SSRFmap.git",
    "https://github.com/tarunkant/Gopherus.git",
    "https://github.com/ticarpi/jwt_tool.git",
    "https://github.com/r0oth3x49/ghauri.git",
    "https://github.com/maurosoria/dirsearch.git",
    "https://github.com/projectdiscovery/nuclei-templates.git",
    "https://github.com/danielmiessler/SecLists.git",
    "https://github.com/assetnote/wordlists.git",
    "https://github.com/dolevf/graphql-cop.git",
    "https://github.com/nikitastupin/clairvoyance.git"
)

foreach ($repo in $repos) {
    $dir = [System.IO.Path]::GetFileNameWithoutExtension($repo)
    if (Test-Path $dir) {
        Ok "$dir already cloned, pulling..."
        Set-Location $dir
        git pull -q 2>$null
        Set-Location ..
    } else {
        Log "Cloning $dir..."
        try { git clone -q $repo; Ok $dir } catch { Warn "$dir failed" }
    }
}

# ─────────────────────────────────────────────────────────────
# Nuclei templates
# ─────────────────────────────────────────────────────────────
Banner "Nuclei templates"
if (Get-Command nuclei -ErrorAction SilentlyContinue) {
    nuclei -update-templates -silent 2>$null
    Ok "Templates updated"
}

# ─────────────────────────────────────────────────────────────
# Install Claude Code skills
# ─────────────────────────────────────────────────────────────
Banner "Claude Code skills"

$resp = Read-Host "Install skills to ~/.claude/skills/ globally? [Y/n]"
if ($resp -notmatch '^[Nn]$') {
    $skillDst = "$env:USERPROFILE\.claude\skills"
    if (-not (Test-Path $skillDst)) { New-Item -ItemType Directory -Path $skillDst -Force | Out-Null }
    $bbRoot = Split-Path -Parent $PSCommandPath
    Copy-Item -Path "$bbRoot\skills\*" -Destination $skillDst -Recurse -Force
    Ok "30 skills installed to $skillDst"
} else {
    Warn "Skipped — install later with: Copy-Item -Recurse skills\* `$env:USERPROFILE\.claude\skills\"
}

# ─────────────────────────────────────────────────────────────
# Done
# ─────────────────────────────────────────────────────────────
Banner "Done"
Ok "Installation complete."
Write-Host ""
Log "Next steps:"
Write-Host "  1. Restart PowerShell to refresh PATH"
Write-Host "  2. nuclei -version       # verify"
Write-Host "  3. Get a free Chaos API key: https://chaos.projectdiscovery.io"
Write-Host "  4. claude `"hunt this H1 program at <target>`""
Write-Host ""
Log "Tools cloned to: $env:USERPROFILE\tools\"
Log "Skills:          $env:USERPROFILE\.claude\skills\"
Log "Read first:      docs\7-question-gate.md"
Write-Host ""
