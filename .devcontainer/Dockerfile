FROM mcr.microsoft.com/devcontainers/go:1.23-bullseye

# Install specific Go version that Terraform uses
ARG GO_VERSION=1.23.3
RUN wget -O go.tar.gz https://go.dev/dl/go${GO_VERSION}.linux-amd64.tar.gz \
    && rm -rf /usr/local/go \
    && tar -C /usr/local -xzf go.tar.gz \
    && rm go.tar.gz

# Install Terraform and related tools
ARG TERRAFORM_VERSION=1.9.8
RUN wget -O terraform.zip https://releases.hashicorp.com/terraform/${TERRAFORM_VERSION}/terraform_${TERRAFORM_VERSION}_linux_amd64.zip \
    && unzip terraform.zip -d /usr/local/bin \
    && rm terraform.zip \
    && terraform version

# Install additional development tools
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
    && apt-get clean -y && rm -rf /var/lib/apt/lists/*

# Install Go development tools - essential tools only
# Pin gopls to v0.16.2 which is compatible with Go 1.23
RUN go install golang.org/x/tools/gopls@v0.16.2 \
    && go install github.com/go-delve/delve/cmd/dlv@latest \
    && go install github.com/golangci/golangci-lint/cmd/golangci-lint@latest \
    && go install golang.org/x/tools/cmd/goimports@latest \
    && go install github.com/fatih/gomodifytags@latest \
    && go install github.com/josharian/impl@latest \
    && go install github.com/davidrjenni/reftools/cmd/fillstruct@latest \
    && go install github.com/rogpeppe/godef@latest \
    && go install github.com/ramya-rao-a/go-outline@latest \
    && go install github.com/uudashr/gopkgs/v2/cmd/gopkgs@latest \
    && go install github.com/cweill/gotests/gotests@latest \
    && go install github.com/fatih/motion@latest \
    && go install github.com/koron/iferr@latest \
    && go install honnef.co/go/tools/cmd/staticcheck@latest \
    && go install github.com/nishanths/exhaustive/cmd/exhaustive@latest \
    && go install github.com/segmentio/golines@latest \
    && go install mvdan.cc/gofumpt@latest \
    && go install github.com/google/go-licenses@latest \
    && go install golang.org/x/vuln/cmd/govulncheck@latest

# Install Protocol Buffer compiler and plugins
RUN apt-get update && apt-get install -y protobuf-compiler \
    && go install google.golang.org/protobuf/cmd/protoc-gen-go@latest \
    && go install google.golang.org/grpc/cmd/protoc-gen-go-grpc@latest \
    && apt-get clean -y && rm -rf /var/lib/apt/lists/*

# Install Terraform development specific tools
RUN go install github.com/hashicorp/hcl/v2/cmd/hclfmt@latest \
    && go install github.com/minamijoyo/hcledit@latest \
    && go install github.com/terraform-docs/terraform-docs@latest

# Install AWS CLI (useful for testing AWS provider-related code)
RUN curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip" \
    && unzip awscliv2.zip \
    && ./aws/install \
    && rm -rf awscliv2.zip aws

# Install Azure CLI (useful for testing Azure provider-related code)
RUN curl -sL https://aka.ms/InstallAzureCLIDeb | bash

# Install Google Cloud SDK (useful for testing GCP provider-related code)
RUN echo "deb [signed-by=/usr/share/keyrings/cloud.google.gpg] https://packages.cloud.google.com/apt cloud-sdk main" | tee -a /etc/apt/sources.list.d/google-cloud-sdk.list \
    && curl https://packages.cloud.google.com/apt/doc/apt-key.gpg | apt-key --keyring /usr/share/keyrings/cloud.google.gpg add - \
    && apt-get update && apt-get install -y google-cloud-cli \
    && apt-get clean -y && rm -rf /var/lib/apt/lists/*

# Install HashiCorp tools
RUN wget -O- https://apt.releases.hashicorp.com/gpg | gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg \
    && echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | tee /etc/apt/sources.list.d/hashicorp.list \
    && apt-get update && apt-get install -y \
        packer \
        vault \
        consul \
        nomad \
        waypoint \
    && apt-get clean -y && rm -rf /var/lib/apt/lists/*

# Install terraform-equivalence-testing tool
RUN go install github.com/hashicorp/terraform-equivalence-testing@latest

# Changie removed - was causing build issues

# Install additional testing tools
RUN go install github.com/mfridman/tparse@latest \
    && go install github.com/rakyll/gotest@latest \
    && go install github.com/kyoh86/richgo@latest \
    && go install github.com/onsi/ginkgo/v2/ginkgo@latest

# Configure the existing vscode user (already in base image)
ARG USERNAME=vscode
ARG USER_UID=1000
ARG USER_GID=$USER_UID

# Ensure vscode user has sudo access
RUN echo $USERNAME ALL=\(root\) NOPASSWD:ALL > /etc/sudoers.d/$USERNAME \
    && chmod 0440 /etc/sudoers.d/$USERNAME

# Set up Go workspace and fix home directory permissions
USER root
RUN mkdir -p /go/pkg /go/bin /go/src && \
    chown -R $USERNAME:$USERNAME /go && \
    rm -rf /home/$USERNAME/.vscode-server && \
    mkdir -p /home/$USERNAME/.vscode-server/data/Machine && \
    mkdir -p /home/$USERNAME/.vscode-server/bin && \
    mkdir -p /home/$USERNAME/.vscode-server/extensions && \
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
        sed -i 's/plugins=([^)]*)/plugins=(git golang docker terraform aws kubectl zsh-autosuggestions zsh-syntax-highlighting)/' ~/.zshrc; \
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

# Switch back to non-root user
USER $USERNAME

# Set working directory
WORKDIR /workspace