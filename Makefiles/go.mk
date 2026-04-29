# go.mk — Managing Go

GO_RELEASE = 1.24
GO_DOWNLOAD_URL = https://go.dev/dl/?mode=json
GO_INSTALL_DIR = /usr/local
BIN_DIR = /usr/local/bin
SUDO = sudo

.PHONY: version-go
version-go: ## Show installed version Go
	@if command -v go >/dev/null; then \
		echo "go: $$(go version | awk '{print substr($$3,3)}')"; \
	else \
		echo "go: not installed"; \
	fi

.PHONY: uninstall-go
uninstall-go: ## Uninstall Go
	@echo "Uninstall Go..."
	@$(SUDO) rm -rf $(GO_INSTALL_DIR)/go
	@$(SUDO) rm -f $(BIN_DIR)/go $(BIN_DIR)/gofmt
	@echo "Go uninstalled"

.PHONY: version-go-check
version-go-check: ## Check available version Go
	@echo "Check version Go..."
	@current=$$(go version 2>/dev/null | awk '{print substr($$3, 3)}'); \
	if [ -z "$$current" ]; then \
		echo "Go not installed"; \
		exit 1; \
	fi; \
	latest=$$(curl -s $(GO_DOWNLOAD_URL) | grep -o '"version": *"go$(GO_RELEASE)\.[0-9]*"' | sed 's/"version": *"go\([0-9]*\.[0-9]*\.[0-9]*\)"/\1/' | sort -V | tail -n1); \
	current_minor=$$(echo "$$current" | cut -d. -f1,2); \
	latest_minor=$$(echo "$$latest" | cut -d. -f1,2); \
	echo "Current version: $$current"; \
	echo "Last version in release $(GO_RELEASE): $$latest"; \
	if [ "$$(echo "$$current_minor" | cut -d. -f1,2 | tr -d '.')" -lt "$$(echo "$(GO_RELEASE)" | tr -d '.')" ]; then \
		echo "Go version $$current is older than required $(GO_RELEASE). Please upgrade."; \
		exit 1; \
	elif [ "$$current_minor" = "$(GO_RELEASE)" ] && [ "$$current" != "$$latest" ]; then \
		echo "Upgrade available to $$latest"; \
		echo "Execute: make install-go"; \
	elif [ "$$current_minor" = "$(GO_RELEASE)" ]; then \
		echo "The latest version in $(GO_RELEASE) is installed"; \
	else \
		echo "Go version $$current is newer than $(GO_RELEASE). This is acceptable."; \
		echo "To use this release, set: GO_RELEASE=$$current_minor"; \
	fi

.PHONY: go-update-if-needed
go-update-if-needed:
	@echo "Checking if an update is needed..."
	@current=$$(go version 2>/dev/null | awk '{print substr($$3, 3)}'); \
	latest=$$(curl -s $(GO_DOWNLOAD_URL) | grep -o '"version": *"go$(GO_RELEASE)\.[0-9]*"' | sed 's/"version": *"go\([0-9]*\.[0-9]*\.[0-9]*\)"/\1/' | sort -V | tail -n1); \
	if [ -z "$$current" ]; then \
		echo "Go is not installed. Installing a new version: $$latest..."; \
	elif [ "$$current" = "$$latest" ]; then \
		echo "Latest version installed $$latest"; \
		exit 0; \
	else \
		echo "Update Go from $$current to $$latest..."; \
	fi; \
	file="go$$latest.linux-amd64.tar.gz"; \
	echo "Download $$file..."; \
	wget -q --show-progress "https://dl.google.com/go/$$file" || { echo "Download error"; exit 1; }; \
	$(SUDO) rm -rf $(GO_INSTALL_DIR)/go; \
	$(SUDO) tar -C $(GO_INSTALL_DIR) -xzf "$$file"; \
	rm "$$file"; \
	echo "Go successfully updated/installed: $$latest"; \
	echo "Check version..."; \
	go version

.PHONY: install-go 
install-go: go-update-if-needed ## Update/install Go
