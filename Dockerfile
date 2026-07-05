FROM nvidia/cuda:12.8.1-cudnn-runtime-ubuntu24.04

ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    GIT_PYTHON_GIT_EXECUTABLE=/usr/bin/git \
    GIT_PYTHON_REFRESH=quiet

RUN apt-get update && apt-get install -y --no-install-recommends \
    python3 \
    python3-venv \
    python3-pip \
    git \
    curl \
    wget \
    ca-certificates \
    build-essential \
    libgl1 \
    libglib2.0-0 \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

RUN git clone https://github.com/comfyanonymous/ComfyUI.git /app

RUN python3 -m venv /venv
ENV PATH="/venv/bin:$PATH"

RUN pip install --upgrade pip setuptools wheel

RUN pip install -r /app/requirements.txt
RUN pip install -r /app/manager_requirements.txt

RUN pip uninstall -y torch torchvision torchaudio || true
RUN pip install torch torchvision torchaudio \
    --extra-index-url https://download.pytorch.org/whl/cu130

RUN mkdir -p /app/custom_nodes

RUN git clone https://github.com/cubiq/ComfyUI_IPAdapter_plus.git /app/custom_nodes/ComfyUI_IPAdapter_plus && \
    git clone https://github.com/cubiq/ComfyUI_InstantID.git /app/custom_nodes/ComfyUI_InstantID && \
    git clone https://github.com/Fannovel16/comfyui_controlnet_aux.git /app/custom_nodes/comfyui_controlnet_aux && \
    git clone https://github.com/ltdrdata/ComfyUI-Impact-Pack.git /app/custom_nodes/ComfyUI-Impact-Pack && \
    git clone https://github.com/pythongosssss/ComfyUI-Custom-Scripts.git /app/custom_nodes/ComfyUI-Custom-Scripts

RUN find /app/custom_nodes -maxdepth 2 -name requirements.txt -print0 | \
    xargs -0 -I {} /venv/bin/pip install -r "{}"

RUN mkdir -p /app/models /app/input /app/output /app/user

EXPOSE 8188

CMD ["python", "main.py", "--listen", "0.0.0.0", "--port", "8188", "--enable-manager"]
