# kubectl.mk — Managing kubectl

BIN_DIR = /usr/local/bin
SUDO = sudo

.PHONY: kubectl-version
version-kubectl: ## Show installed version kubectl
	@if command -v kubectl >/dev/null; then \
		echo "kubectl: $$(kubectl version --client --output=json 2>/dev/null | grep -o '"gitVersion": "[^"]*"' | cut -d'"' -f4 | sed 's/v//')"; \
	else \
		echo "kubectl: not installed"; \
	fi

.PHONY: uninstall-kubectl
uninstall-kubectl: ## Uninstall kubectl
	@echo "Uninstall kubectl..."
	@$(SUDO) rm -f $(BIN_DIR)/kubectl
	@echo "kubectl uninstalled"

.PHONY: install-kubectl
install-kubectl: ## Update/install kubectl
	@echo "Check kubectl..."
	@if command -v kubectl >/dev/null; then \
		current=$$(kubectl version --client --output=json 2>/dev/null | grep -o '"gitVersion":"[^"]*"' | cut -d'"' -f4); \
		echo "Current version kubectl: $$current"; \
	else \
		echo "kubectl not installed"; \
		current=""; \
	fi; \
	latest=$$(curl -sL https://dl.k8s.io/release/stable.txt); \
	echo "Last version: $$latest"; \
	if [ "$$current" = "$$latest" ]; then \
		echo "The latest version kubectl is installed"; \
		exit 0; \
	fi; \
	echo "Downloading kubectl $$latest..."; \
	curl -LO "https://dl.k8s.io/release/$$latest/bin/linux/amd64/kubectl" || { echo "Download error"; exit 1; }; \
	$(SUDO) install -o root -g root -m 0755 kubectl $(BIN_DIR)/kubectl; \
	rm -f kubectl; \
	echo "kubectl installed/updated: $$latest"; \
	kubectl version --client
