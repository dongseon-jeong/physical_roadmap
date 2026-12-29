FROM ghcr.io/astral-sh/uv:latest AS uv
FROM ubuntu:24.04
COPY --from=uv /uv /usr/local/bin/uv
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    git git-lfs ca-certificates build-essential curl libegl1 libgl1 libglfw3 libglib2.0-0 \
    libx11-6 libxrender1 libxext6 libgomp1 libusb-1.0-0 libglvnd0 libgles2 \
    && rm -rf /var/lib/apt/lists/*
ENV UV_HTTP_TIMEOUT=600 UV_LINK_MODE=copy UV_PYTHON_PREFERENCE=only-managed
ARG RL_REF=main
WORKDIR /opt/duck
RUN git lfs install && git init && git remote add origin https://github.com/pollen-robotics/microduck_rl.git \
    && git fetch --depth=1 origin "$RL_REF" && git checkout --detach FETCH_HEAD \
    && git submodule update --init --recursive && git rev-parse HEAD > /opt/rl-version
# RUN uv sync --locked && uv pip install --python .venv/bin/python tensorboard \
#     && test -x .venv/bin/train && test -x .venv/bin/play && rm -rf /root/.cache/uv
# Install MicroDuck dependencies
RUN uv sync --locked

# Install TensorBoard
RUN uv pip install \
    --python .venv/bin/python \
    tensorboard

# Force CUDA-enabled PyTorch for ARM64
RUN uv pip install \
    --python .venv/bin/python \
    --reinstall-package torch \
    --index https://download.pytorch.org/whl/cu129 \
    "torch==2.9.1+cu129"

# Validate PyTorch CUDA build
RUN .venv/bin/python -c "\
import torch; \
print('Torch:', torch.__version__); \
print('CUDA:', torch.version.cuda); \
assert torch.version.cuda is not None, 'CPU-only PyTorch installed'"

RUN test -x .venv/bin/train \
    && test -x .venv/bin/play \
    && rm -rf /root/.cache/uv

ENV PATH="/opt/duck/.venv/bin:${PATH}" PYTHONUNBUFFERED=1
COPY start.sh /opt/start.sh
ENTRYPOINT ["bash","/opt/start.sh"]

