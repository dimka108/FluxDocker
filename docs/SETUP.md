# FluxDocker Setup Guide

Complete step-by-step instructions to prepare, build, and launch your FluxDocker image with host directory mounting for artifacts.

## Prerequisites

- Docker installed and running
- NVIDIA Docker runtime (for GPU support)
- Hugging Face account and token (for gated FLUX models)
- Pre-downloaded AI models (optional but recommended)

## Step 1: Clone and Prepare Repository

```bash
# Clone the repository
git clone https://github.com/alisson-anjos/FluxDocker.git
cd FluxDocker

# Make scripts executable
chmod +x *.sh
```

## Step 2: Prepare Models (Recommended)

### Option A: Include Models in Docker Image (Faster startup)

1. **Create model directory structure:**
   ```bash
   ./organize-models.sh
   ```

2. **Copy your pre-downloaded models to the appropriate directories:**
   ```
   models/
   ├── vae/
   │   └── ae.safetensors                    # FLUX VAE
   ├── unet/
   │   └── flux1-dev-Q8_0.gguf              # FLUX UNet (quantized)
   ├── clip/
   │   ├── clip_l.safetensors               # CLIP text encoder
   │   └── t5-v1_1-xxl-encoder-Q8_0.gguf    # T5 text encoder (quantized)
   ├── controlnet/
   │   └── diffusion_pytorch_model.safetensors # ControlNet model
   └── LLM/
       └── Florence-2-large-ft.bin           # Florence-2 vision model
   ```

3. **Enable model copying in Dockerfile:**
   Edit `Dockerfile` and uncomment the line:
   ```dockerfile
   # COPY models/ /ComfyUI/models/
   ```
   to:
   ```dockerfile
   COPY models/ /ComfyUI/models/
   ```

### Option B: Download Models After Container Start

Skip the model preparation - you'll download them after the container starts.

## Step 3: Build Docker Image

```bash
# Basic build
docker build -t flux-comfyui:latest .

# Or with custom CUDA/PyTorch versions
docker build \
  --build-arg CUDA_VERSION="12.6.3" \
  --build-arg CUDNN_VERSION="8.9.7" \
  --build-arg UBUNTU_VERSION="22.04" \
  --build-arg PYTORCH="2.5.1" \
  -t flux-comfyui:latest .
```

## Step 4: Create Host Directories for Artifacts

Create directories on your host system to store input/output data:

```bash
# Create host directories
mkdir -p ~/flux-workspace/{input,output,training,workflows,loras}

# Directory structure:
# ~/flux-workspace/
# ├── input/          # Input images for processing
# ├── output/         # Generated images and ComfyUI outputs
# ├── training/       # Training datasets for LoRA
# ├── workflows/      # ComfyUI workflow files
# └── loras/          # Trained LoRA models
```

## Step 5: Launch Container

### Basic Launch with Volume Mounts

```bash
docker run -d \
  --name flux-comfyui \
  --gpus all \
  -p 8188:8188 \
  -p 8888:8888 \
  -p 7860:7860 \
  -p 2222:22 \
  -v ~/flux-workspace:/workspace \
  -e JUPYTER_TOKEN="your-secure-token" \
  -e HF_TOKEN="your-huggingface-token" \
  flux-comfyui:latest
```

### Advanced Launch with Separate Volume Mounts

```bash
docker run -d \
  --name flux-comfyui \
  --gpus all \
  -p 8188:8188 \
  -p 8888:8888 \
  -p 7860:7860 \
  -p 2222:22 \
  -v ~/flux-workspace/input:/workspace/input \
  -v ~/flux-workspace/output:/workspace/output \
  -v ~/flux-workspace/training:/workspace/training_set \
  -v ~/flux-workspace/workflows:/workspace/workflows \
  -v ~/flux-workspace/loras:/workspace/LoRas \
  -v ~/flux-workspace:/workspace/shared \
  -e JUPYTER_TOKEN="your-secure-token" \
  -e HF_TOKEN="your-huggingface-token" \
  flux-comfyui:latest
```

### Port Explanations

- `8188` - ComfyUI web interface
- `8888` - JupyterLab
- `7860` - ai-toolkit Gradio interface
- `2222` - SSH access (if enabled)

## Step 6: Container Initialization

### If Models Were NOT Included in Build

```bash
# Enter the container
docker exec -it flux-comfyui bash

# Download all models (requires HF_TOKEN for FLUX)
bash /download-all.sh
```

### If Models Were Included in Build

The container is ready to use immediately after startup.

## Step 7: Access Services

Once the container is running, access these services:

- **ComfyUI**: http://localhost:8188
- **JupyterLab**: http://localhost:8888 (token: your-secure-token)
- **ai-toolkit**: http://localhost:7860

## Host Directory Usage Patterns

### Input Directory (`~/flux-workspace/input/`)
- Place source images for img2img workflows
- Store reference images for LoRA training preparation
- Upload images for processing in ComfyUI

### Output Directory (`~/flux-workspace/output/`)
- ComfyUI saves generated images here
- Contains temp files from generation processes
- Processed images from various workflows

### Training Directory (`~/flux-workspace/training/`)
- Training datasets with images and corresponding `.txt` caption files
- Organized subdirectories by training subject
- Example structure:
  ```
  training/
  ├── my-subject/
  │   ├── image001.jpg
  │   ├── image001.txt
  │   ├── image002.jpg
  │   └── image002.txt
  ```

### LoRAs Directory (`~/flux-workspace/loras/`)
- Trained LoRA model files (.safetensors)
- Training checkpoints and intermediate saves
- Configuration files for trained models

### Workflows Directory (`~/flux-workspace/workflows/`)
- ComfyUI workflow JSON files
- Custom node configurations
- Workflow templates and presets

## LoRA Training Workflow

1. **Prepare training data** in `~/flux-workspace/training/my-subject/`
2. **Edit training config** in container at `/ai-toolkit/config/train_lora.yaml`
3. **Update paths** in config:
   ```yaml
   datasets:
     - folder_path: "/workspace/training_set/my-subject"
   training_folder: "/workspace/LoRas"
   ```
4. **Start training:**
   ```bash
   docker exec -it flux-comfyui bash
   cd /ai-toolkit
   python run.py config/train_lora.yaml
   ```
5. **Find trained model** in `~/flux-workspace/loras/`

## Container Management

```bash
# Stop container
docker stop flux-comfyui

# Start existing container
docker start flux-comfyui

# View logs
docker logs flux-comfyui

# Remove container
docker rm flux-comfyui

# Remove image
docker rmi flux-comfyui:latest
```

## Troubleshooting

### GPU Not Detected
- Ensure NVIDIA Docker runtime is installed
- Check `nvidia-smi` works on host
- Add `--runtime=nvidia` if `--gpus all` doesn't work

### Out of Memory Errors
- Reduce batch size in training configs
- Enable `low_vram: true` in model configs
- Close other GPU-intensive applications

### Models Not Loading
- Verify HF_TOKEN is set and valid
- Check model file permissions in mounted volumes
- Ensure model files are in correct directory structure

### Port Conflicts
- Change host ports if they're already in use:
  ```bash
  -p 8189:8188  # ComfyUI on different port
  ```

## Performance Tips

- Use quantized models (Q8) to reduce VRAM usage
- Mount fast SSD directories for better I/O performance
- Use `--shm-size=2g` for large model loading
- Enable tmpfs for temporary files:
  ```bash
  --tmpfs /tmp:rw,noexec,nosuid,size=2g
  ```