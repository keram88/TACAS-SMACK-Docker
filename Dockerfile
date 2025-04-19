FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

# Install core dependencies
RUN apt-get update && apt-get install -y \
    build-essential \
    curl \
    wget \
    git \
    python3 \
    python3-pip \
    unzip \
    cmake \
    flex \
    bison \
    libgmp-dev \
    libz3-dev \
    openjdk-11-jdk \
    software-properties-common \
    ca-certificates \
    gnupg \
    llvm-12-dev \
    libclang-12-dev \
    libboost-all-dev \
    clang-12 \
    z3 \
    sudo \
    dotnet-sdk-8.0 \
    && rm -rf /var/lib/apt/lists/*

RUN git config --global user.email "you@example.com"
RUN git config --global user.name "Your Name"

# # ------------------------
# # Install Smack
# # ------------------------
# RUN git clone https://github.com/smackers/smack.git /opt/smack && \
#     cd /opt/smack && \
#     git checkout equiv && \
#     git merge origin/boogie-fixes && \
#     git submodule init && \
#     git submodule update && \
#     mkdir build && \
#     cd build && \
#     cmake .. && \
#     make -j$(nproc) && \
#     make install

# Install Python TOML module (used by CVC5's configure script)
RUN pip install toml psutil

# # ------------------------
# # Install Z3 (>= 4.8.12)
# # ------------------------
# RUN git clone https://github.com/Z3Prover/z3.git /opt/z3 && \
#     cd /opt/z3 && \
#     git checkout z3-4.8.12 && \
#     python3 scripts/mk_make.py && \
#     cd build && make -j$(nproc) && make install && \
#     rm -rf /opt/z3/build

# # ------------------------
# # Install CVC5 (>= 1.0.5)
# # ------------------------
# RUN git clone https://github.com/cvc5/cvc5.git /opt/cvc5 && \
#     cd /opt/cvc5 && \
#     git checkout cvc5-1.0.5 && \
#     ./configure.sh --auto-download && \
#     cd build && make -j$(nproc) && make install && \
#     rm -rf /opt/cvc5/build

# # ------------------------
# # Install .NET SDK (required for Boogie)
# # ------------------------
# RUN wget https://packages.microsoft.com/config/ubuntu/22.04/packages-microsoft-prod.deb -O packages-microsoft-prod.deb && \
#     dpkg -i packages-microsoft-prod.deb && \
#     rm packages-microsoft-prod.deb && \
#     apt-get update && \
#     apt-get install -y dotnet-sdk-8.0

# Create a new user named "smacker"
# ------------------------
# Install Smack
# ------------------------
RUN git clone https://github.com/smackers/smack.git   /opt/smack2 && \
    cd /opt/smack2 && \
    git checkout equiv && \
    git merge origin/boogie-fixes && \
    git submodule init && \
    git submodule update && \
    mkdir build && \
    cd build && \
    cmake .. && \
    make -j$(nproc) && \
    make install

RUN useradd -m -s /bin/bash smacker
RUN echo "smacker ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

# Switch to the "smacker" user for subsequent commands
USER smacker
WORKDIR /home/smacker

# ------------------------
# Install Rust (nightly-2021-03-01)
# ------------------------
RUN curl https://sh.rustup.rs -sSf | sh -s -- -y --default-toolchain nightly-2021-03-01
ENV PATH="/root/.cargo/bin:$PATH"

# Install Boogie version 3.5.1
RUN dotnet tool install --global Boogie --version 3.5.1
ENV PATH="$PATH:~/.dotnet/tools"
RUN echo "export PATH=\$PATH:~/.dotnet/tools" >> ~/.bashrc

# ------------------------
# Get experiment repository
# ------------------------
RUN git clone https://github.com/keram88/libm-equiv.git ~/libm-equiv