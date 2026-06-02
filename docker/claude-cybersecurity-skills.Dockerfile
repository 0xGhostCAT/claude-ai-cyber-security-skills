# Claude CyberSecurity Skills all-in-one Docker image
# Build:  docker build -t claude-cybersecurity-skills -f docker/claude-cybersecurity-skills.Dockerfile .
# Run:    docker run -it -v $(pwd)/loot:/loot claude-cybersecurity-skills

FROM kalilinux/kali-rolling:latest

LABEL maintainer="claude-cybersecurity-skills contributors"
LABEL description="Bug bounty arsenal for HackerOne & Bugcrowd hunters"

ENV DEBIAN_FRONTEND=noninteractive
ENV GOPATH=/root/go
ENV PATH=$PATH:/usr/local/go/bin:/root/go/bin

# ─────────────────────────────────────────────────────────────
# System packages
# ─────────────────────────────────────────────────────────────
RUN apt-get update && apt-get install -y --no-install-recommends \
    curl wget git jq unzip zip tar vim nano \
    python3 python3-pip python3-venv pipx \
    build-essential pkg-config libssl-dev libffi-dev \
    nmap masscan \
    chromium \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# ─────────────────────────────────────────────────────────────
# Go
# ─────────────────────────────────────────────────────────────
ARG GO_VERSION=1.22.5
RUN wget -q "https://go.dev/dl/go${GO_VERSION}.linux-amd64.tar.gz" -O /tmp/go.tar.gz \
    && tar -C /usr/local -xzf /tmp/go.tar.gz \
    && rm /tmp/go.tar.gz

# ─────────────────────────────────────────────────────────────
# Go-based tools (parallel install)
# ─────────────────────────────────────────────────────────────
RUN go install -v github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest && \
    go install -v github.com/projectdiscovery/httpx/cmd/httpx@latest && \
    go install -v github.com/projectdiscovery/dnsx/cmd/dnsx@latest && \
    go install -v github.com/projectdiscovery/naabu/v2/cmd/naabu@latest && \
    go install -v github.com/projectdiscovery/nuclei/v3/cmd/nuclei@latest && \
    go install -v github.com/projectdiscovery/katana/cmd/katana@latest && \
    go install -v github.com/projectdiscovery/interactsh/cmd/interactsh-client@latest && \
    go install -v github.com/projectdiscovery/chaos-client/cmd/chaos@latest && \
    go install -v github.com/tomnomnom/assetfinder@latest && \
    go install -v github.com/tomnomnom/waybackurls@latest && \
    go install -v github.com/lc/gau/v2/cmd/gau@latest && \
    go install -v github.com/hakluke/hakrawler@latest && \
    go install -v github.com/ffuf/ffuf/v2@latest && \
    go install -v github.com/hahwul/dalfox/v2@latest && \
    go install -v github.com/tomnomnom/anew@latest && \
    go install -v github.com/tomnomnom/qsreplace@latest && \
    go install -v github.com/tomnomnom/unfurl@latest && \
    go install -v github.com/tomnomnom/gf@latest && \
    go install -v github.com/haccer/subjack@latest && \
    go install -v github.com/Emoe/kxss@latest && \
    go install -v github.com/KathanP19/Gxss@latest

# ─────────────────────────────────────────────────────────────
# Python tools
# ─────────────────────────────────────────────────────────────
RUN pipx install sqlmap && \
    pipx install arjun && \
    pipx install paramspider && \
    pipx install xsstrike && \
    pipx install commix && \
    pipx install wapiti3 && \
    pipx install semgrep && \
    pipx install trufflehog && \
    pipx install git-dumper

# ─────────────────────────────────────────────────────────────
# Cloned tools
# ─────────────────────────────────────────────────────────────
WORKDIR /opt
RUN git clone --depth 1 https://github.com/m4ll0k/SecretFinder.git && \
    git clone --depth 1 https://github.com/GerbenJavado/LinkFinder.git && \
    git clone --depth 1 https://github.com/swisskyrepo/SSRFmap.git && \
    git clone --depth 1 https://github.com/tarunkant/Gopherus.git && \
    git clone --depth 1 https://github.com/ticarpi/jwt_tool.git && \
    git clone --depth 1 https://github.com/r0oth3x49/ghauri.git && \
    git clone --depth 1 https://github.com/maurosoria/dirsearch.git && \
    git clone --depth 1 https://github.com/projectdiscovery/nuclei-templates.git /root/nuclei-templates && \
    git clone --depth 1 https://github.com/danielmiessler/SecLists.git && \
    git clone --depth 1 https://github.com/assetnote/wordlists.git assetnote-wordlists && \
    git clone --depth 1 https://github.com/dolevf/graphql-cop.git && \
    git clone --depth 1 https://github.com/nikitastupin/clairvoyance.git

# ─────────────────────────────────────────────────────────────
# Claude CyberSecurity Skills payload + skills bundle
# ─────────────────────────────────────────────────────────────
WORKDIR /opt/claude-cybersecurity-skills
COPY skills /opt/claude-cybersecurity-skills/skills
COPY playbooks /opt/claude-cybersecurity-skills/playbooks
COPY arsenal /opt/claude-cybersecurity-skills/arsenal
COPY templates /opt/claude-cybersecurity-skills/templates
COPY docs /opt/claude-cybersecurity-skills/docs

# Install skills globally (and project-local if a workspace is mounted)
RUN mkdir -p /root/.claude/skills && \
    cp -r /opt/claude-cybersecurity-skills/skills/* /root/.claude/skills/

# Merge custom nuclei templates
RUN mkdir -p /root/nuclei-templates/claude-cybersecurity-skills && \
    cp -r /opt/claude-cybersecurity-skills/arsenal/nuclei-templates/* /root/nuclei-templates/claude-cybersecurity-skills/ 2>/dev/null || true

# ─────────────────────────────────────────────────────────────
# Workspace
# ─────────────────────────────────────────────────────────────
VOLUME /loot
WORKDIR /loot

CMD ["/bin/bash"]
