ARG CUDA_VERSION="12.6.3"
ARG CUDNN_VERSION="8.9.7"
ARG UBUNTU_VERSION="22.04"
ARG DOCKER_FROM=nvidia/cuda:$CUDA_VERSION-cudnn$CUDNN_VERSION-devel-ubuntu$UBUNTU_VERSION
# https://hub.docker.com/r/nvidia/cuda/tags

FROM $DOCKER_FROM AS base


# Install Python plus openssh, which is our minimum set of required packages.
RUN apt-get update -y && \
    apt-get install -y python3 python3-pip python3-venv && \
    apt-get install -y --no-install-recommends openssh-server openssh-client git git-lfs wget vim zip unzip curl && \
    python3 -m pip install --upgrade pip setuptools wheel && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*


# Install nginx
RUN apt-get update && \
apt-get install -y nginx

# Copy the 'default' configuration file to the appropriate location
COPY default /etc/nginx/sites-available/default

ENV JUPYTER_TOKEN=""
ENV PATH="/usr/local/cuda/bin:${PATH}"

ARG PYTORCH="2.5.1"
ARG CUDA="124"
RUN pip3 install --no-cache-dir -U torch==$PYTORCH torchvision torchaudio --extra-index-url https://download.pytorch.org/whl/cu$CUDA

COPY --chmod=755 scripts/docker/start-ssh-only.sh /start.sh
COPY --chmod=755 scripts/docker/start-original.sh /start-original.sh
COPY --chmod=755 scripts/docker/comfyui-on-workspace.sh /comfyui-on-workspace.sh
COPY --chmod=755 scripts/docker/ai-toolkit-on-workspace.sh /ai-toolkit-on-workspace.sh

# Clone the git repo and install requirements in the same RUN command to ensure they are in the same layer
RUN git clone git@github.com:comfyanonymous/ComfyUI.git && \
    cd ComfyUI && \
    pip3 install -r requirements.txt && \
    cd custom_nodes && \
    git clone git@github.com:ltdrdata/ComfyUI-Manager.git && \
    cd /ComfyUI

WORKDIR /workspace

EXPOSE 8188

RUN apt-get install -y libgl1-mesa-glx libglib2.0-0 libgomp1

# Add Jupyter Notebook
RUN pip3 install jupyterlab
EXPOSE 8888


# Add download scripts for additional models
COPY --chmod=755 scripts/downloads/download-controlnet.sh /download-controlnet.sh
COPY --chmod=755 scripts/downloads/download-florence-2.sh /download-florence-2.sh
COPY --chmod=755 scripts/downloads/download-workflows.sh /download-workflows.sh
COPY --chmod=755 scripts/setup/update-workflow-script.sh /update-workflow-script.sh
COPY --chmod=755 scripts/downloads/download-all.sh /download-all.sh
COPY --chmod=755 scripts/downloads/make-venv.sh /make-venv.sh
COPY --chmod=755 scripts/downloads/download-flux-models.sh /download-flux-models.sh

# ComfyUI-GGUF
RUN cd /ComfyUI/custom_nodes && \
    git clone git@github.com:city96/ComfyUI-GGUF.git && \
    cd ComfyUI-GGUF && \
    pip3 install -r requirements.txt

# ComfyUI_essentials
RUN cd /ComfyUI/custom_nodes && \
    git clone git@github.com:cubiq/ComfyUI_essentials.git && \
    cd ComfyUI_essentials && \
    pip3 install -r requirements.txt

# was-node-suite-comfyui
RUN cd /ComfyUI/custom_nodes && \
    git clone git@github.com:WASasquatch/was-node-suite-comfyui.git && \
    cd was-node-suite-comfyui && \
    pip3 install -r requirements.txt

# ComfyUI-Florence2
RUN cd /ComfyUI/custom_nodes && \
    git clone git@github.com:kijai/ComfyUI-Florence2.git && \
    cd ComfyUI-Florence2 && \
    pip3 install -r requirements.txt && \
    mkdir /ComfyUI/models/LLM

# ComfyUI-Easy-Use
RUN cd /ComfyUI/custom_nodes && \
    git clone git@github.com:yolain/ComfyUI-Easy-Use.git && \
    cd ComfyUI-Easy-Use && \
    pip3 install -r requirements.txt

# ComfyUI-Impact-Subpack
RUN cd /ComfyUI/custom_nodes && \
    git clone git@github.com:ltdrdata/ComfyUI-Impact-Pack.git && \
    cd ComfyUI-Impact-Pack && \
    pip3 install -r requirements.txt && \
    python3 install.py

# Comfyrol Studio
RUN cd /ComfyUI/custom_nodes && \
    git clone git@github.com:Suzie1/ComfyUI_Comfyroll_CustomNodes.git

# KJNodes
RUN cd /ComfyUI/custom_nodes && \
    git clone git@github.com:kijai/ComfyUI-KJNodes.git && \
    cd ComfyUI-KJNodes && \
    pip3 install -r requirements.txt

# rgthree
RUN cd /ComfyUI/custom_nodes && \
    git clone git@github.com:rgthree/rgthree-comfy.git && \
    cd rgthree-comfy && \
    pip3 install -r requirements.txt


# ComfyUI_LayerStyle
# RUN cd /ComfyUI/custom_nodes && \
#     git clone git@github.com:chflame163/ComfyUI_LayerStyle.git && \
#     cd ComfyUI_LayerStyle && \
#     pip3 install -r requirements.txt


# AI-Toolkit
RUN cd / && \
    git clone git@github.com:ostris/ai-toolkit.git && \
    cd ai-toolkit && \
    git submodule update --init --recursive && \
    pip3 install -r requirements.txt


# copy default train_lora.yaml file
COPY --chmod=644 config/ai-toolkit/train_lora.yaml /ai-toolkit/config/train_lora.yaml
COPY --chmod=755 config/ai-toolkit/caption_images.py /caption_images.py

# Create model directories
RUN mkdir -p /ComfyUI/models/vae \
    && mkdir -p /ComfyUI/models/unet \
    && mkdir -p /ComfyUI/models/clip \
    && mkdir -p /ComfyUI/models/controlnet \
    && mkdir -p /ComfyUI/models/LLM

# Copy pre-downloaded models (optional - comment out if you don't have models locally)
# Uncomment the lines below if you have models in a local models/ directory
# COPY models/ /ComfyUI/models/

EXPOSE 7860

CMD [ "/start.sh" ]
