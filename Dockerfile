FROM lscr.io/linuxserver/vscodium-web:1.107.18627-ls1

# Should be automatically set to amd64 or arm64
ARG TARGETARCH

RUN apt-get update -y -q && \
    apt-get install -y -q \
    fontconfig \
    openssh-client \
    python-is-python3 \
    python3-venv \
    unzip \
    wget \
    && \
    apt-get clean -y -q && \
    rm -rf /var/lib/apt/lists/*

RUN curl -fsSL https://deb.nodesource.com/setup_24.x | sh - && \
    apt-get install -y -q nodejs

RUN cd /opt && \
    curl -sfL https://go.dev/dl/go1.25.5.linux-${TARGETARCH}.tar.gz | tar -zxf -

ARG KUBECTL_VERSION=1.35.0
ARG HELM_VERSION=4.0.4
ARG STERN_VERION=1.33.1
RUN curl -sfL https://dl.k8s.io/release/v${KUBECTL_VERSION}/bin/linux/${TARGETARCH}/kubectl -o /usr/local/bin/kubectl && \
    chmod +x /usr/local/bin/kubectl && \
    curl -sfL https://get.helm.sh/helm-v${HELM_VERSION}-linux-${TARGETARCH}.tar.gz | \
        tar -zxf- -C /usr/local/bin --strip-components=1 linux-${TARGETARCH}/helm && \
    curl -sfL https://github.com/stern/stern/releases/download/v${STERN_VERION}/stern_${STERN_VERION}_linux_${TARGETARCH}.tar.gz | \
        tar -zxf- -C /usr/local/bin stern

# vscodium web still can't find the font
RUN cd /tmp && \
    curl -sSfLO https://download.jetbrains.com/fonts/JetBrainsMono-2.304.zip && \
    unzip -q JetBrainsMono-2.304.zip "fonts/ttf/*" && \
    mv fonts/ttf /usr/share/fonts/truetype/jetbrains && \
    rm -rf JetBrainsMono-2.304.zip fonts && \
    fc-cache -f
