# DevTools Installer

A modular `Makefile`-based tool to install, update, and manage common development and DevOps tools like Go, kubectl, Helm, and k9s.

> ✅ **Simple** · ✅ **Modular** · ✅ **Automated** · ✅ **No dependencies**

---

## 🚀 Features

- **Install, update, or uninstall** tools with a single command.
- **Automatic version detection** and updates to the latest stable release.
- **Modular design**: add new tools by creating a `.mk` file.
- **Self-documenting**: run `make` to see help.
- **Works on Linux and WSL** (macOS support can be added).

Supported tools:
- [Go](https://golang.org)
- [kubectl](https://kubernetes.io/docs/tasks/kubectl/)
- [Helm](https://helm.sh)
- [k9s](https://k9scli.io)

---

## 📦 Prerequisites

- `make`
- `curl` or `wget`
- `sudo` (for installing to `/usr/local/bin`)

---

## 📁 Project Structure

The project consists of:
- `Makefile` — the main entry point.
- `Makefiles/` directory — contains individual `.mk` files for each tool (e.g., `go.mk`, `kubectl.mk`).

Each tool defines standardized targets:
- `install-<tool>`
- `version-<tool>`
- `uninstall-<tool>`

The main `Makefile` automatically discovers these files and aggregates common goals like `install-dev-tools` and `version-dev-tools`.

---

## 🧩 Usage

### Show Help (default)
```bash
make
```
Displays a list of all available commands.

### Install All Tools
```bash
make install-dev-tools
```
Installs or updates Go, kubectl, Helm, and k9s to their latest stable versions.

### Check Versions of All Tools
```bash
make version-dev-tools
```
Prints the current version of each installed tool.

### Install or Update a Single Tool
```bash
make install-go
make install-kubectl
make install-helm
make install-k9s
```
### Show Version of a Specific Tool
```bash
make version-go
make version-kubectl
# etc.
```
### Uninstall All Tools
```bash
make uninstall-dev-tools
```
Removes all installed tools.

### List Detected Tools
```bash
make list-tools
```
Shows which tools are currently recognized by the system.

---
## 🔧 Add a New Tool
To add support for a new tool (e.g., `terraform`):

1. Create a new file: `mk/terraform.mk`
2. Define the standard targets:
```makefile
# mk/terraform.mk

.PHONY: install-terraform
install-terraform: ## Update/install terraform
	@echo "Installing Terraform..."
	# Add download and install logic here

.PHONY: version-terraform
version-terraform: ## Show installed version terraform
	@echo "Terraform: $$(terraform version 2>/dev/null | head -1 || echo 'not installed')"

.PHONY: uninstall-terraform
uninstall-terraform: ## Uninstall terraform
	@echo "Removing Terraform..."
	$(SUDO) rm -f $(BIN_DIR)/terraform
```
That’s it! The tool is now included in `install-dev-tools`, `version-dev-tools`, and `uninstall-dev-tools`.

---

## 🛠 Tips
- Use `make -n` to preview commands without executing them (dry run).

- Run `make list-tools` to verify your new tool is detected.

- **Customize Go version**: Set `GO_RELEASE` to specify the Go version branch (e.g., `1.24`, `1.25`).
  ```bash
  make version-go-check GO_RELEASE=1.25
  make install-go GO_RELEASE=1.25
  ```
  The version check allows any Go version that is **not older** than the specified `GO_RELEASE`.

---

### 📄 License
MIT — free to use, modify, and distribute.

---
