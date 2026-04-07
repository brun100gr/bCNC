FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y \
    python3 \
    python3-pip \
    python3-venv \
    python3-tk \
    git \
    x11-apps \
    && rm -rf /var/lib/apt/lists/*

# venv
RUN python3 -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

# Clona bCNC
RUN git clone https://github.com/vlachoudis/bCNC.git /opt/bCNC

# Dipendenze Python COMPLETE (testate)
RUN pip install --no-cache-dir \
    numpy \
    pyserial \
    pillow \
    svgelements \
    shapely \
    scipy

# Utente non root
RUN useradd -ms /bin/bash cncuser
RUN chown -R cncuser:cncuser /opt/bCNC

USER cncuser
WORKDIR /opt/bCNC

CMD ["python3", "-m", "bCNC"]