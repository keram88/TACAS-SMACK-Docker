FROM ubuntu:24.04

ENV SMACKDIR=/home/user/smack
ENV LIBMDIR=/home/user/libm-equiv

RUN apt-get update && \
      apt-get -y install \
      software-properties-common \
      wget \
      sudo \
      g++ \
      git


# Borrowed from JFS
# Create `user` user for container with password `user`.  and give it
# password-less sudo access
RUN useradd -m user && \
    echo user:user | chpasswd && \
    cp /etc/sudoers /etc/sudoers.bak && \
    echo 'user  ALL=(root) NOPASSWD: ALL' >> /etc/sudoers

USER user

# Add the current directory to `/home/user/smack`
ADD --chown=user . $SMACKDIR

# Install SMACK
WORKDIR $SMACKDIR
RUN git clone https://github.com/smackers/smack.git && \
    cd smack && \
    git checkout equiv && \
    INSTALL_RUST=1 INSTALL_CVC5=1 bin/build.sh

# ------------------------
# Get experiment repository
# ------------------------
RUN git clone https://github.com/keram88/libm-equiv.git $LIBMDIR

# Add SMACK environment to bashrc
RUN echo "source /home/user/smack/smack.environment" >> ~/.bashrc

WORKDIR $LIBMDIR