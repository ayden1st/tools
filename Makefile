# Makefile — Automatically include and aggregate targets from module files
MK_DIR = Makefiles
MK_FILES := $(wildcard $(MK_DIR)/*.mk)

# Include all .mk files
ifneq ($(MK_FILES),)
    include $(MK_FILES)
else
    $(error No .mk files found in $(MK_DIR))
endif

# Extract tool names from filenames (e.g., mk/go.mk → go)
TOOLS := $(notdir $(basename $(MK_FILES)))

GO_RELEASE = 1.24
GO_DOWNLOAD_URL = https://go.dev/dl/?mode=json
GO_INSTALL_DIR = /usr/local
BIN_DIR = /usr/local/bin
SUDO = sudo

# ==============================================================================
# Help
# ==============================================================================

.DEFAULT_GOAL := help
.PHONY: help
help:
	@grep -hE '^[A-Za-z0-9_ \-]*?:.*##.*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}'

# ==============================================================================
# Aggregate global targets
# ==============================================================================

.PHONY: version-dev-tools
version-dev-tools: $(addprefix version-, $(TOOLS)) ## Show verions all tools

.PHONY: uninstall-dev-tools
uninstall-dev-tools: $(addprefix uninstall-, $(TOOLS)) ## Uninstall all tools
	@echo "All tools uninstalled"

.PHONY: install-dev-tools
install-dev-tools: $(addprefix install-, $(TOOLS)) ## Install/Update all tools
	@echo "All tools installed or updated"

# ==============================================================================
# Utilities
# ==============================================================================

.PHONY: list-tools
list-tools:
	@echo "   Detected tools: $(TOOLS)"
	@echo "   Available prefixed targets:"
	@echo "   make install-<tool>   — Install or update tool"
	@echo "   make version-<tool>   — Show tool version"
	@echo "   make uninstall-<tool> — Uninstall tool"
