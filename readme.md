# FluxDocker

A well-structured Docker environment for AI image generation and training with FLUX.1, ComfyUI, ai-toolkit, and JupyterLab.

## 🚀 Quick Start

```bash
# Clone and setup
git clone https://github.com/alisson-anjos/FluxDocker.git
cd FluxDocker
make setup

# Configure environment
cp .env.example .env
# Edit .env with your tokens

# Build and start
make build
make up

# Download models (if not included in build)
make models
```

Access services:
- **ComfyUI**: http://localhost:8188
- **JupyterLab**: http://localhost:8888
- **ai-toolkit**: http://localhost:7860

## 📁 Repository Structure

```
FluxDocker/
├── config/                     # Configuration files
│   └── ai-toolkit/            # ai-toolkit configurations
├── docs/                      # Documentation
│   ├── CLAUDE.md             # Claude Code guidance
│   ├── SETUP.md              # Detailed setup guide
│   └── readme.md             # Original readme
├── scripts/                   # Organized scripts
│   ├── docker/               # Docker startup scripts
│   ├── downloads/            # Model download scripts
│   └── setup/                # Setup utilities
├── templates/                 # Workflow templates
│   └── workflows/            # ComfyUI workflows
├── Dockerfile                # Main Docker configuration
├── docker-compose.yml        # Container orchestration
├── Makefile                  # Management commands
└── .env.example              # Environment configuration template
```

## 🛠 Management Commands

Use the Makefile for easy project management:

```bash
make help        # Show all available commands
make setup       # Initial project setup
make build       # Build Docker image
make up          # Start containers
make down        # Stop containers
make logs        # Show container logs
make shell       # Open container shell
make models      # Download AI models
make train       # Start LoRA training
make clean       # Clean up resources
```

## 🔧 Configuration

### Environment Variables (.env)
```bash
# Build configuration
CUDA_VERSION=12.6.3
PYTORCH=2.5.1

# Service ports
COMFYUI_PORT=8188
JUPYTER_PORT=8888

# Authentication
JUPYTER_TOKEN=your-secure-token
HF_TOKEN=your-huggingface-token

# Directory paths
WORKSPACE_DIR=./workspace
```

### Pre-installed ComfyUI Extensions
- ComfyUI-GGUF (quantized models)
- ComfyUI_essentials
- was-node-suite-comfyui
- ComfyUI-Florence2
- ComfyUI-Easy-Use
- ComfyUI-Impact-Pack
- ComfyUI_Comfyroll_CustomNodes
- ComfyUI-KJNodes
- rgthree-comfy

## 📊 Usage Workflows

### Image Generation
1. Start container: `make up`
2. Open ComfyUI: http://localhost:8188
3. Load workflow from `templates/workflows/`
4. Generate images (saved to `workspace/output/`)

### LoRA Training
1. Place training images in `workspace/training/subject-name/`
2. Add corresponding `.txt` caption files
3. Configure `config/ai-toolkit/train_lora.yaml`
4. Start training: `make train`
5. Find trained models in `workspace/loras/`

### Model Management
```bash
# Include models in Docker build (recommended)
./scripts/downloads/organize-models.sh  # Create structure
# Copy your models to models/ directory
# Uncomment COPY line in Dockerfile
make build

# Or download after container start
make up
make models
```

## 🐳 Advanced Docker Usage

### Custom Build Args
```bash
docker-compose build \
  --build-arg CUDA_VERSION=12.6.3 \
  --build-arg PYTORCH=2.5.1
```

### Volume Mounting
```bash
# Separate mounts for organized workflow
docker-compose up  # Uses volumes defined in docker-compose.yml
```

### Resource Limits
Edit `docker-compose.yml`:
```yaml
deploy:
  resources:
    limits:
      memory: 16g
    reservations:
      devices:
        - driver: nvidia
          count: 1
```

## 🔍 Troubleshooting

### Common Issues
- **GPU not detected**: Install nvidia-docker2
- **Out of memory**: Enable `low_vram: true` in configs
- **Port conflicts**: Change ports in `.env`
- **Model download fails**: Check HF_TOKEN validity

### Logs and Debugging
```bash
make logs           # Container logs
make shell          # Interactive debugging
docker-compose ps   # Service status
```

## 📚 Documentation

- [Detailed Setup Guide](docs/SETUP.md) - Complete setup instructions
- [Claude Code Guide](docs/CLAUDE.md) - For AI-assisted development
- [Original README](docs/readme.md) - Original project documentation

## 🤝 Contributing

1. Fork the repository
2. Create feature branch: `git checkout -b feature-name`
3. Test changes: `make dev-build && make up`
4. Submit pull request

## 📄 License

See [LICENSE](LICENSE) file for details.

## 🙏 Credits

Based on [ValyrianTech's ComfyUI with FLUX](https://github.com/ValyrianTech/ComfyUI_with_Flux)