# k9s.mk — Managing k9s

BIN_DIR = /usr/local/bin
SUDO = sudo

.PHONY: k9s-version
version-k9s: ## Show installed version k9s
	@if command -v k9s >/dev/null; then \
		echo "k9s: $$(k9s version --short 2>/dev/null | awk '{print $$2}' | sed 's/v//' | head -1)"; \
	else \
		echo "k9s: not installed"; \
	fi

.PHONY: uninstall-k9s
uninstall-k9s: ## Uninstall k9s
	@echo "Uninstall k9s..."
	@$(SUDO) rm -f $(BIN_DIR)/k9s
	@echo "k9s uninstalled"


.PHONY: install-k9s
install-k9s: ## Update/install k9s
	@echo "Check k9s..."
	@if command -v k9s >/dev/null; then \
		current=$$(k9s version --short 2>/dev/null | awk '{print $$3}' | sed 's/v//'); \
		echo "Current version K9s: $$current"; \
	else \
		echo "k9s not installed"; \
		current=""; \
	fi; \
	latest=$$(curl -s https://api.github.com/repos/derailed/k9s/releases/latest | grep '"tag_name":' | sed -E 's/.*"v?([^"]+)".*/\1/'); \
	echo "Last version: v$$latest"; \
	if [ "$$current" = "$$latest" ]; then \
		echo "The latest version k9s is installed"; \
		exit 0; \
	fi; \
	echo "Install/update k9s to v$$latest..."; \
	url="https://github.com/derailed/k9s/releases/download/v$$latest/k9s_Linux_amd64.tar.gz"; \
	curl -LO $$url || { echo "Download error"; exit 1; }; \
	tar -xzf k9s_Linux_amd64.tar.gz k9s || { echo "Extract error"; exit 1; }; \
	$(SUDO) install -m 0755 k9s $(BIN_DIR)/k9s; \
	rm -f k9s_Linux_amd64.tar.gz k9s; \
	echo "k9s installed/updated: v$$latest"; \
	k9s version --short
