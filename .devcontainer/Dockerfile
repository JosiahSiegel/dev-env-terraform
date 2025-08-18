# syntax=docker/dockerfile:1
# Multi-stage optimized Dockerfile for Terraform Development
# This uses multi-stage builds to cache dependencies and tools separately
# BuildKit inline cache ensures all layers are cached automatically

# Stage 1: Base tools and dependencies that rarely change
# Using golang:bookworm which includes Go 1.25.0 (required by Terraform)
# This matches Terraform's recommendation to use golang base image
# bookworm (Debian 12) is more stable than latest (Debian 13/trixie)
FROM golang:bookworm AS base-tools

# Create vscode user early (golang image doesn't have it)
ARG USERNAME=vscode
ARG USER_UID=1000
ARG USER_GID=$USER_UID

RUN groupadd --gid $USER_GID $USERNAME \
    && useradd --uid $USER_UID --gid $USER_GID -m $USERNAME \
    && apt-get update \
    && apt-get install -y sudo \
    && echo $USERNAME ALL=\(root\) NOPASSWD:ALL > /etc/sudoers.d/$USERNAME \
    && chmod 0440 /etc/sudoers.d/$USERNAME

# Install system packages (rarely change)
RUN apt-get update && export DEBIAN_FRONTEND=noninteractive \
    && apt-get -y install --no-install-recommends \
        build-essential \
        ca-certificates \
        curl \
        git \
        gnupg \
        jq \
        less \
        lsb-release \
        make \
        netcat \
        openssh-client \
        pkg-config \
        python3-pip \
        ripgrep \
        software-properties-common \
        sudo \
        tree \
        unzip \
        vim \
        wget \
        zip \
        zsh \
        shellcheck \
        yamllint \
        bash-completion \
        dnsutils \
        htop \
        tmux \
        protobuf-compiler \
    && apt-get clean -y && rm -rf /var/lib/apt/lists/*

# Stage 2: Go tools (change occasionally)
FROM base-tools AS go-tools

# Install Go development tools with specific versions
# Pin versions for reproducibility
RUN go install golang.org/x/tools/gopls@v0.16.2 \
    && go install github.com/go-delve/delve/cmd/dlv@v1.22.0 \
    && go install github.com/golangci/golangci-lint/cmd/golangci-lint@v1.55.2 \
    && go install golang.org/x/tools/cmd/goimports@latest \
    && go install github.com/fatih/gomodifytags@v1.16.0 \
    && go install github.com/josharian/impl@v1.2.0 \
    && go install github.com/davidrjenni/reftools/cmd/fillstruct@latest \
    && go install github.com/rogpeppe/godef@v1.1.2 \
    && go install github.com/ramya-rao-a/go-outline@v0.0.0-20210608161538-9736a4bde949 \
    && go install github.com/uudashr/gopkgs/v2/cmd/gopkgs@v2.1.2 \
    && go install github.com/cweill/gotests/gotests@v1.6.0 \
    && go install github.com/fatih/motion@v1.2.0 \
    && go install github.com/koron/iferr@v0.0.0-20180615142939-bb332a3b1d91 \
    && go install honnef.co/go/tools/cmd/staticcheck@v0.4.6 \
    && go install github.com/nishanths/exhaustive/cmd/exhaustive@v0.12.0 \
    && go install github.com/segmentio/golines@v0.11.0 \
    && go install mvdan.cc/gofumpt@v0.5.0 \
    && go install github.com/google/go-licenses@v1.6.0 \
    && go install golang.org/x/vuln/cmd/govulncheck@latest

# Stage 3: Protocol buffer and gRPC tools
FROM go-tools AS protobuf-tools

RUN go install google.golang.org/protobuf/cmd/protoc-gen-go@v1.31.0 \
    && go install google.golang.org/grpc/cmd/protoc-gen-go-grpc@v1.3.0

# Stage 4: Terraform specific tools
FROM protobuf-tools AS terraform-tools

# Install Terraform
ARG TERRAFORM_VERSION=1.9.8
RUN wget -O terraform.zip https://releases.hashicorp.com/terraform/${TERRAFORM_VERSION}/terraform_${TERRAFORM_VERSION}_linux_amd64.zip \
    && unzip terraform.zip -d /usr/local/bin \
    && rm terraform.zip \
    && terraform version

# Install Terraform development tools
RUN go install github.com/hashicorp/hcl/v2/cmd/hclfmt@latest \
    && go install github.com/minamijoyo/hcledit@latest \
    && go install github.com/terraform-docs/terraform-docs@latest \
    && go install github.com/hashicorp/terraform-equivalence-testing@latest

# Stage 5: Cloud provider CLIs (change occasionally)
FROM terraform-tools AS cloud-tools

# Install Docker CLI for Docker-in-Docker functionality
RUN curl -fsSL https://download.docker.com/linux/debian/gpg | apt-key add - \
    && echo "deb [arch=amd64] https://download.docker.com/linux/debian $(lsb_release -cs) stable" | tee /etc/apt/sources.list.d/docker.list \
    && apt-get update \
    && apt-get install -y docker-ce-cli \
    && apt-get clean -y && rm -rf /var/lib/apt/lists/*

# Install GitHub CLI
RUN curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg \
    && chmod go+r /usr/share/keyrings/githubcli-archive-keyring.gpg \
    && echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | tee /etc/apt/sources.list.d/github-cli.list > /dev/null \
    && apt-get update \
    && apt-get install -y gh \
    && apt-get clean -y && rm -rf /var/lib/apt/lists/*

# AWS CLI
RUN curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip" \
    && unzip awscliv2.zip \
    && ./aws/install \
    && rm -rf awscliv2.zip aws

# Azure CLI
RUN curl -sL https://aka.ms/InstallAzureCLIDeb | bash

# Google Cloud SDK
RUN echo "deb [signed-by=/usr/share/keyrings/cloud.google.gpg] https://packages.cloud.google.com/apt cloud-sdk main" | tee -a /etc/apt/sources.list.d/google-cloud-sdk.list \
    && curl https://packages.cloud.google.com/apt/doc/apt-key.gpg | apt-key --keyring /usr/share/keyrings/cloud.google.gpg add - \
    && apt-get update && apt-get install -y google-cloud-cli \
    && apt-get clean -y && rm -rf /var/lib/apt/lists/*

# Stage 6: HashiCorp tools
FROM cloud-tools AS hashicorp-tools

RUN wget -O- https://apt.releases.hashicorp.com/gpg | gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg \
    && echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | tee /etc/apt/sources.list.d/hashicorp.list \
    && apt-get update && apt-get install -y \
        packer \
        vault \
        consul \
        nomad \
        waypoint \
    && apt-get clean -y && rm -rf /var/lib/apt/lists/*

# Stage 7: Testing tools
FROM hashicorp-tools AS testing-tools

RUN go install github.com/mfridman/tparse@v0.13.2 \
    && go install github.com/rakyll/gotest@v0.0.6 \
    && go install github.com/kyoh86/richgo@v0.3.12 \
    && go install github.com/onsi/ginkgo/v2/ginkgo@v2.13.2

# Stage 8: Final runtime stage
FROM testing-tools AS runtime

# vscode user already created in base-tools stage
ARG USERNAME=vscode
ARG USER_UID=1000
ARG USER_GID=$USER_UID

# Set up Go workspace and fix home directory permissions
USER root
RUN mkdir -p /go/pkg /go/bin /go/src /go/cache && \
    chown -R $USERNAME:$USERNAME /go && \
    chmod -R 755 /go && \
    rm -rf /home/$USERNAME/.vscode-server && \
    mkdir -p /home/$USERNAME/.vscode-server/data/Machine && \
    mkdir -p /home/$USERNAME/.vscode-server/bin && \
    mkdir -p /home/$USERNAME/.vscode-server/extensions && \
    mkdir -p /home/$USERNAME/.vscode-server/logs && \
    mkdir -p /home/$USERNAME/.vscode-server/data/User && \
    touch /home/$USERNAME/.vscode-server/data/Machine/.writeMachineSettingsMarker && \
    touch /home/$USERNAME/.vscode-server/data/Machine/.writeMachineMCPConfigMarker && \
    chown -R $USERNAME:$USERNAME /home/$USERNAME && \
    chmod -R 755 /home/$USERNAME

# Configure Oh My Zsh (already installed in base image)
USER $USERNAME
RUN if [ ! -d "${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-autosuggestions" ]; then \
        git clone https://github.com/zsh-users/zsh-autosuggestions ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-autosuggestions; \
    fi \
    && if [ ! -d "${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting" ]; then \
        git clone https://github.com/zsh-users/zsh-syntax-highlighting.git ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting; \
    fi \
    && if [ -f ~/.zshrc ]; then \
        sed -i 's/plugins=([^)]*)/plugins=(git golang docker terraform aws zsh-autosuggestions zsh-syntax-highlighting)/' ~/.zshrc; \
    fi

# Set up bash completion
RUN echo 'source /etc/bash_completion' >> ~/.bashrc \
    && echo 'complete -C /usr/local/bin/terraform terraform' >> ~/.bashrc

# Switch back to root for final setup
USER root

# Set the default shell to bash
ENV SHELL=/bin/bash

# Clean up
RUN apt-get autoremove -y \
    && apt-get clean -y \
    && rm -rf /var/lib/apt/lists/*

# Verify Git is installed and accessible
RUN which git && git --version

# Switch back to non-root user
USER $USERNAME

# Configure Git safe directories for mounted repositories
RUN git config --global --add safe.directory /workspace/terraform \
    && git config --global --add safe.directory /workspace \
    && git config --global --add safe.directory /workspace/dev-env-terraform \
    && git config --global --add safe.directory '*'

# Set working directory (will be created when volume is mounted)
WORKDIR /workspace