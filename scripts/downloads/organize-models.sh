#!/bin/bash

# organize-models.sh
# Script to organize downloaded models into the correct directory structure for Docker build

echo "Creating models directory structure..."

# Create the directory structure
mkdir -p models/vae
mkdir -p models/unet
mkdir -p models/clip
mkdir -p models/controlnet
mkdir -p models/LLM

echo "Directory structure created. Please copy your models to the following locations:"
echo ""
echo "FLUX Models (from Hugging Face):"
echo "  models/vae/ae.safetensors"
echo "  models/unet/flux1-dev-Q8_0.gguf"
echo "  models/clip/clip_l.safetensors"
echo "  models/clip/t5-v1_1-xxl-encoder-Q8_0.gguf"
echo ""
echo "ControlNet Models:"
echo "  models/controlnet/diffusion_pytorch_model.safetensors"
echo ""
echo "Florence-2 Models:"
echo "  models/LLM/Florence-2-large-ft.bin"
echo ""
echo "After copying your models, uncomment the COPY line in the Dockerfile:"
echo "  # COPY models/ /ComfyUI/models/"
echo "  becomes:"
echo "  COPY models/ /ComfyUI/models/"
echo ""
echo "Then build with: docker build -t your-image-name ."