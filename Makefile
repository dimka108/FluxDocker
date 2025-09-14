# FluxDocker Makefile for easy project management

# Default values
IMAGE_NAME ?= flux-comfyui
TAG ?= latest
WORKSPACE ?= ./workspace

# Colors for output
CYAN = \033[96m
GREEN = \033[92m
YELLOW = \033[93m
RED = \033[91m
NC = \033[0m # No Color

.PHONY: help build up down setup clean logs shell models organize

help: ## Show this help message
	@echo "$(CYAN)FluxDocker Management Commands$(NC)"
	@echo ""
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "$(GREEN)%-15s$(NC) %s\n", $$1, $$2}' $(MAKEFILE_LIST)

setup: ## Initial setup - create directories and copy env file
	@echo "$(CYAN)Setting up FluxDocker environment...$(NC)"
	@mkdir -p $(WORKSPACE)/{input,output,training,loras,workflows}
	@mkdir -p models_cache
	@if [ ! -f .env ]; then cp .env.example .env; echo "$(YELLOW)Created .env file from .env.example$(NC)"; fi
	@echo "$(GREEN)Setup complete!$(NC)"
	@echo "$(YELLOW)Edit .env file to configure your environment$(NC)"

build: ## Build Docker image
	@echo "$(CYAN)Building Docker image...$(NC)"
	docker-compose build

up: ## Start containers
	@echo "$(CYAN)Starting FluxDocker containers...$(NC)"
	docker-compose up -d
	@echo "$(GREEN)Containers started!$(NC)"
	@echo "$(YELLOW)Access services at:$(NC)"
	@echo "  ComfyUI: http://localhost:8188"
	@echo "  JupyterLab: http://localhost:8888"
	@echo "  ai-toolkit: http://localhost:7860"

down: ## Stop and remove containers
	@echo "$(CYAN)Stopping containers...$(NC)"
	docker-compose down

restart: down up ## Restart containers

logs: ## Show container logs
	docker-compose logs -f flux-comfyui

shell: ## Open shell in running container
	docker-compose exec flux-comfyui bash

models: ## Download models inside container
	@echo "$(CYAN)Downloading models...$(NC)"
	docker-compose exec flux-comfyui bash -c "/download-all.sh"

organize: ## Create model directory structure
	@echo "$(CYAN)Creating model directory structure...$(NC)"
	./scripts/downloads/organize-models.sh

clean: ## Clean up containers and images
	@echo "$(YELLOW)Cleaning up Docker resources...$(NC)"
	docker-compose down --volumes
	docker image rm $(IMAGE_NAME):$(TAG) 2>/dev/null || true
	docker system prune -f

status: ## Show container status
	@echo "$(CYAN)Container Status:$(NC)"
	docker-compose ps

train: ## Start LoRA training (requires training data in workspace/training)
	@echo "$(CYAN)Starting LoRA training...$(NC)"
	docker-compose exec flux-comfyui bash -c "cd /ai-toolkit && python run.py config/train_lora.yaml"

# Development helpers
dev-build: ## Build without cache for development
	docker-compose build --no-cache

dev-shell: ## Development shell with mounted code
	docker run -it --rm --gpus all \
		-v $(PWD):/workspace/FluxDocker \
		-v $(PWD)/workspace:/workspace \
		$(IMAGE_NAME):$(TAG) bash

backup: ## Backup workspace and models
	@echo "$(CYAN)Creating backup...$(NC)"
	tar -czf backup-$(shell date +%Y%m%d-%H%M%S).tar.gz workspace/ models_cache/ .env
	@echo "$(GREEN)Backup created!$(NC)"