# CodePath 判题沙箱：Java 17 / C++17 / Python3 / Node.js / Go / Rust / C#(Mono) / Kotlin + 可选 nsjail
# 外层 docker run 另施 --network=none / cgroup / seccomp / cap-drop
FROM docker.m.daocloud.io/library/ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive
ARG WITH_NSJAIL=1
ARG KOTLIN_VERSION=1.9.24

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      openjdk-17-jdk-headless \
      g++ \
      python3 \
      nodejs \
      golang-go \
      rustc \
      mono-mcs \
      mono-runtime \
      coreutils \
      time \
      ca-certificates \
      curl \
      unzip \
      git \
      build-essential \
      pkg-config \
      flex \
      bison \
      libprotobuf-dev \
      protobuf-compiler \
      libnl-route-3-dev \
 && curl -fsSL "https://github.com/JetBrains/kotlin/releases/download/v${KOTLIN_VERSION}/kotlin-compiler-${KOTLIN_VERSION}.zip" \
      -o /tmp/kotlin.zip \
 && unzip -q /tmp/kotlin.zip -d /opt \
 && ln -sf /opt/kotlinc/bin/kotlinc /usr/local/bin/kotlinc \
 && ln -sf /opt/kotlinc/bin/kotlin /usr/local/bin/kotlin \
 && rm -f /tmp/kotlin.zip \
 && apt-get purge -y curl unzip || true \
 && rm -rf /var/lib/apt/lists/*

# nsjail：编译失败不阻断镜像（run.sh 会自动降级为 timeout）
RUN if [ "$WITH_NSJAIL" = "1" ]; then \
      git clone --depth 1 https://github.com/google/nsjail.git /tmp/nsjail \
      && make -C /tmp/nsjail \
      && cp /tmp/nsjail/nsjail /usr/local/bin/nsjail \
      && rm -rf /tmp/nsjail \
      || echo "WARN: nsjail build skipped"; \
    fi \
 && apt-get purge -y git build-essential pkg-config flex bison || true \
 && apt-get autoremove -y || true \
 && rm -rf /var/lib/apt/lists/*

COPY run.sh /opt/codepath/run.sh
RUN chmod +x /opt/codepath/run.sh \
 && mkdir -p /workspace \
 && chmod 777 /workspace \
 && useradd -r -u 65534 -g nogroup sandbox || true

WORKDIR /workspace
ENTRYPOINT ["/opt/codepath/run.sh"]
