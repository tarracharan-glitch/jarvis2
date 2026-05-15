FROM ubuntu:22.04

# Avoid prompts from apt
ENV DEBIAN_FRONTEND=noninteractive

# Install essential tools
RUN apt-get update && apt-get install -y \
    curl \
    wget \
    git \
    vim \
    nano \
    sudo \
    build-essential \
    python3 \
    python3-pip \
    jq \
    zip \
    unzip \
    ca-certificates \
    gnupg \
    lsb-release \
    && rm -rf /var/lib/apt/lists/*

# Install Docker
RUN curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg \
    && echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null \
    && apt-get update \
    && apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# Install GitHub CLI
RUN curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg \
    && chmod go+r /usr/share/keyrings/githubcli-archive-keyring.gpg \
    && echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | tee /etc/apt/sources.list.d/github-cli.list > /dev/null \
    && apt-get update \
    && apt-get install gh -y

# Install Node.js 20.x (LTS)
RUN curl -fsSL https://deb.nodesource.com/setup_20.x | bash - \
    && apt-get install -y nodejs

# Install Temurin OpenJDK 21 and Maven
RUN wget -O - https://packages.adoptium.net/artifactory/api/gpg/key/public | gpg --dearmor -o /usr/share/keyrings/adoptium-archive-keyring.gpg \
    && echo "deb [signed-by=/usr/share/keyrings/adoptium-archive-keyring.gpg] https://packages.adoptium.net/artifactory/deb jammy main" | tee /etc/apt/sources.list.d/adoptium.list > /dev/null \
    && apt-get update \
    && apt-get install -y temurin-21-jdk maven \
    && rm -rf /var/lib/apt/lists/*

# Set JAVA_HOME for Temurin
ENV JAVA_HOME=/usr/lib/jvm/temurin-21-jdk-arm64

# Remove any existing AWS CLI v1 and install AWS CLI v2 for ARM64
RUN apt-get remove -y awscli || true \
    && curl "https://awscli.amazonaws.com/awscli-exe-linux-aarch64.zip" -o "awscliv2.zip" \
    && unzip awscliv2.zip \
    && ./aws/install \
    && rm -rf awscliv2.zip aws/

# Install Google Cloud SDK (gcloud CLI)
RUN echo "deb [signed-by=/usr/share/keyrings/cloud.google.gpg] https://packages.cloud.google.com/apt cloud-sdk main" | tee -a /etc/apt/sources.list.d/google-cloud-sdk.list \
    && curl https://packages.cloud.google.com/apt/doc/apt-key.gpg | gpg --dearmor -o /usr/share/keyrings/cloud.google.gpg \
    && apt-get update \
    && apt-get install -y google-cloud-cli \
    && rm -rf /var/lib/apt/lists/*

# Install MCP servers globally
RUN npm install -g @notionhq/notion-mcp-server

# Install uv (Python package manager)
RUN pip3 install uv

# Install temporal server
RUN curl -L "https://temporal.download/cli/archive/latest?platform=linux&arch=amd64" -o temporal.tar.gz \
 && tar -xzf temporal.tar.gz \
 && mv temporal /usr/local/bin/ \
 && rm temporal.tar.gz

# Create a user 'jarvis' with sudo privileges and add to docker group
RUN useradd -m -s /bin/bash jarvis && \
    usermod -aG sudo jarvis && \
    usermod -aG docker jarvis && \
    echo 'jarvis ALL=(ALL) NOPASSWD:ALL' >> /etc/sudoers

# Set working directory to jarvis-assistant (will be mounted from host)
WORKDIR /home/jarvis/jarvis-assistant
USER jarvis

# Create AWS and GCP config directories
RUN mkdir -p /home/jarvis/.aws /home/jarvis/.config/gcloud

# Install Playwright dependencies and browsers as jarvis user
RUN sudo npx playwright install-deps && npx playwright install chromium

# Create Chrome symlink for ARM64 compatibility with MCP Playwright
RUN sudo mkdir -p /opt/google/chrome && \
    sudo ln -sf /home/jarvis/.cache/ms-playwright/chromium-1124/chrome-linux/chrome /opt/google/chrome/chrome

# Install Terraform
RUN curl -fsSL https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg \
    && echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list > /dev/null \
    && sudo apt-get update \
    && sudo apt-get install -y terraform \
    && sudo rm -rf /var/lib/apt/lists/*

# Install Deno for status line script
RUN curl -fsSL https://deno.land/install.sh | sudo DENO_INSTALL=/usr/local sh

# Install yq for YAML processing in task management system
RUN wget -qO /tmp/yq https://github.com/mikefarah/yq/releases/latest/download/yq_linux_arm64 \
    && sudo mv /tmp/yq /usr/local/bin/yq \
    && sudo chmod +x /usr/local/bin/yq

# Set environment variables
ENV HOME=/home/jarvis
ENV PATH=/usr/local/bin:/home/jarvis/.local/bin:$PATH

# Install Claude Code CLI
ARG CACHEBUST=1
RUN sudo npm install -g @anthropic-ai/claude-code

# Default command
CMD ["/bin/bash"]