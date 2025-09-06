FROM nvidia/cuda:12.4.1-cudnn-devel-ubuntu22.04

ENV DEBIAN_FRONTEND=noninteractive \
    PIP_PREFER_BINARY=1 \
    PYTHONUNBUFFERED=1

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

WORKDIR /workspace

# Upgrade apt packages and install required dependencies
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
      python3-dev \
      python3-pip \
      python3-venv \
      fonts-dejavu-core \
      rsync \
      git \
      jq \
      moreutils \
      aria2 \
      wget \
      curl \
      libglib2.0-0 \
      libsm6 \
      libgl1 \
      libxrender1 \
      libxext6 \
      ffmpeg \
      libgoogle-perftools4 \
      libtcmalloc-minimal4 \
      procps && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

RUN git clone https://github.com/comfyanonymous/ComfyUI.git /workspace/ComfyUI

RUN mkdir -p /workspace/ComfyUI/models/checkpoints/sdxl && \
    # Mistoon_anime
    curl -L \
      -H "Authorization: Bearer 363b60b79d89074e7634bf6fba1ad61f" \
      -o /workspace/ComfyUI/models/checkpoints/sdxl/Mistoon_anime.safetensors \
      "https://civitai.com/api/download/models/1540184?type=Model&format=SafeTensor&size=pruned&fp=fp16" && \
    # Perfect_Illustrious
    curl -L \
      -H "Authorization: Bearer 363b60b79d89074e7634bf6fba1ad61f" \
      -o /workspace/ComfyUI/models/checkpoints/sdxl/perfect_illustriousXL.safetensors \
      "https://civitai.com/api/download/models/1873831?type=Model&format=SafeTensor&size=pruned&fp=fp16" && \
    # Illustrious
    wget -O /workspace/ComfyUI/models/checkpoints/sdxl/waiNSFWIllustrious_v130.safetensors \
      "https://huggingface.co/SiE69/Illoustrious_Checkpoint_Collection/resolve/main/waiNSFWIllustrious_v130.safetensors"

RUN python3 -m venv /workspace/venv && \
    /workspace/venv/bin/pip install --upgrade pip && \
    /workspace/venv/bin/pip install torch torchvision torchaudio --extra-index-url https://download.pytorch.org/whl/cu129 && \
    /workspace/venv/bin/pip install -r /workspace/ComfyUI/requirements.txt && \
    /workspace/venv/bin/pip install runpod==1.7.10 boto3 requests

# Add RunPod Handler and Docker container start script
COPY start.sh handler.py ./

# Add validation schemas
COPY schemas /workspace/schemas

# Add workflows
COPY workflows /workflows

# Start the container
RUN chmod +x /workspace/start.sh
ENTRYPOINT ["/workspace/start.sh"]
