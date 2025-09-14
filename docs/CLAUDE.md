# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This repository contains Docker configuration and scripts to create a containerized environment for AI image generation and training, specifically designed for:

- **FLUX.1 dev** - AI image generation model
- **ComfyUI** - Node-based UI for stable diffusion workflows
- **ai-toolkit** - LoRA training toolkit
- **JupyterLab** - Interactive development environment

The Docker image is designed for RunPod deployment but can be used in other containerized environments.

## Architecture

### Container Structure
- **Base Image**: nvidia/cuda with configurable CUDA/CUDNN versions
- **Primary Applications**:
  - ComfyUI server (port 8188) at `/ComfyUI`
  - JupyterLab server (port 8888)
  - ai-toolkit for LoRA training at `/ai-toolkit`
  - Gradio interface (port 7860) for ai-toolkit

### Key Directories
- `/workspace` - Main working directory for user data
- `/ComfyUI` - ComfyUI installation with custom nodes
- `/ai-toolkit` - LoRA training toolkit installation
- `/ComfyUI/models/` - Model storage (checkpoints, VAE, LoRAs, etc.)

## Common Development Commands

### Quick Start with Makefile
```bash
make setup    # Create directories and .env
make build    # Build Docker image
make up       # Start containers
make models   # Download models (if not included)
```

### Building the Docker Image

#### Option 1: Build with models included (recommended)
1. Organize your downloaded models using the helper script:
   ```bash
   ./scripts/downloads/organize-models.sh
   ```

2. Copy your models to the created directory structure:
   ```
   models/
   ├── vae/ae.safetensors
   ├── unet/flux1-dev-Q8_0.gguf
   ├── clip/clip_l.safetensors
   ├── clip/t5-v1_1-xxl-encoder-Q8_0.gguf
   ├── controlnet/diffusion_pytorch_model.safetensors
   └── LLM/Florence-2-large-ft.bin
   ```

3. Uncomment the model copy line in the Dockerfile:
   ```dockerfile
   COPY models/ /ComfyUI/models/
   ```

4. Build the image:
   ```bash
   docker build -t [username]/[image-name]:[tag] .
   ```

#### Option 2: Build without models (original method)
```bash
docker build -t [username]/[image-name]:[tag] .
```

With custom versions:
```bash
docker build \
  --build-arg CUDA_VERSION="12.6.3" \
  --build-arg CUDNN_VERSION="8.9.7" \
  --build-arg UBUNTU_VERSION="22.04" \
  --build-arg PYTORCH="2.5.1" \
  -t [username]/[image-name]:[tag] .
```

### Container Initialization
If you built without models (Option 2), run the model download script after container startup:
```bash
bash /download-all.sh
```

This downloads FLUX models, ControlNet, Florence-2, and workflow files.

### Starting Services
- **SSH only**: `/start-ssh-only.sh`
- **Full services**: `/start-original.sh`
- **ComfyUI in workspace**: `/comfyui-on-workspace.sh`
- **ai-toolkit in workspace**: `/ai-toolkit-on-workspace.sh`

### LoRA Training
Configure training in `/ai-toolkit/config/train_lora.yaml`, then run:
```bash
cd /ai-toolkit
python run.py config/train_lora.yaml
```

Training data should be placed in `/workspace/training_set` with corresponding `.txt` caption files.

## Pre-installed ComfyUI Custom Nodes

- ComfyUI-GGUF (quantized model support)
- ComfyUI_essentials
- was-node-suite-comfyui
- ComfyUI-Florence2 (vision-language model)
- ComfyUI-Easy-Use
- ComfyUI-Impact-Subpack
- Comfyrol Studio
- KJNodes
- rgthree

## Key Configuration Files

- `Dockerfile` - Main container definition with customizable CUDA/PyTorch versions
- `ai-toolkit/train_lora.yaml` - LoRA training configuration template
- `default` - Nginx configuration for web services
- `workflows/FLUX_Q8_GGUF.json` - ComfyUI workflow for quantized FLUX

## Environment Variables

- `JUPYTER_TOKEN` - JupyterLab access token
- `HF_TOKEN` - Hugging Face token for downloading gated models like FLUX
- `PUBLIC_KEY` - SSH public key for container access

## Model Requirements

The FLUX.1-dev model requires a Hugging Face token due to gating. Set `HF_TOKEN` environment variable before running `download-flux-models.sh`.