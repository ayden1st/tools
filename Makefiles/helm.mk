# helm.mk — Managing Helm

BIN_DIR = /usr/local/bin
SUDO = sudo

.PHONY: helm-version
version-helm: ## Show installed version Helm
	@if command -v helm >/dev/null; then \
		echo "helm: $$(helm version --short 2>/dev/null | sed 's/v//')"; \
	else \
		echo "helm: not installed"; \
	fi

.PHONY: uninstall-helm
uninstall-helm: ## Uninstall Helm
	@echo "Uninstall Helm..."
	@$(SUDO) rm -f $(BIN_DIR)/helm
	@echo "Helm uninstalled"

.PHONY: install-helm
install-helm: ## Update/install Helm
	@echo "Check Helm..."
	@if command -v helm >/dev/null; then \
		current=$$(helm version --short 2>/dev/null | sed 's/v//'); \
		echo "Current version Helm: $$current"; \
	else \
		echo "Helm not installed"; \
		current=""; \
	fi; \
	latest=$$(curl -s https://api.github.com/repos/helm/helm/releases/latest | grep '"tag_name":' | sed -E 's/.*"v?([^"]+)".*/\1/'); \
	echo "Last version: v$$latest"; \
	if [ "$$current" = "$$latest" ]; then \
		echo "The latest version Helm is installed"; \
		exit 0; \
	fi; \
	echo "Install/update Helm to v$$latest..."; \
	curl -fsSL -o get_helm.sh https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 || { echo "Download error"; exit 1; }; \
	chmod 700 get_helm.sh; \
	$(SUDO) ./get_helm.sh --version v$$latest; \
	rm -f get_helm.sh; \
	echo "Helm updated/installed: v$$latest"; \
	helm version --short
