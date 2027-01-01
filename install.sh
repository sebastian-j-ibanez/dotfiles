#! /usr/bin/bash

# Interactive install script for dotfile dependencies.

# Print help message
print_help() {
    echo "Usage: install.sh [OPTIONS]"
    echo ""
    echo "Interactive install script for dotfiles dependencies"
    echo ""
    echo "Options:"
    echo "  -h, --help       Show this help message"
    echo "  -p, --packages   List base packages"
}

# Print base packages
print_packages() {
    mapfile -t packages < <(grep -v '^#' dependencies/base.packages | grep -v '^$')
    echo "Base packages:"
    printf "  %s\n" "${packages[@]}"
}

# Parse command line arguments
case "${1:-}" in
    -h|--help)
        print_help
        exit 0
        ;;
    -p|--packages)
        print_packages
        exit 0
        ;;
esac

# Ensure gum is installed for interactive selection
if ! command -v gum >/dev/null 2>&1; then
    read -p "gum is required for the interactive installer. Install it with pacman? (y/n): " -r response
    if [[ "$response" =~ ^[Yy]$ ]]; then
        sudo pacman -S --needed gum || exit 1
    else
        echo "Install cancelled."
        exit 1
    fi
fi

# Display setup logo
./utils/install-banner.sh

# Choose components to install (outputs keys in list order)
if ! selection="$(gum choose --no-limit --label-delimiter=":" \
    --header "Select components to install:" \
    "Base packages (pacman):base" \
    "Rust (rustup):rustup" \
    "VS Code:vscode" \
    "go-git-prompt:go-git-prompt" \
    "Shell utilities:shell-utils" \
    "Web dev tools:web-dev-tools" \
    "Helix Haskell grammar fix:fix-helix-haskell")"; then
    echo "Install cancelled."
    exit 0
fi

if [[ -z "$selection" ]]; then
    echo "Nothing selected."
    exit 0
fi

mapfile -t selected <<< "$selection"

for item in "${selected[@]}"; do
    case "$item" in
        base)
            mapfile -t packages < <(grep -v '^#' dependencies/base.packages | grep -v '^$')
            sudo pacman -S "${packages[@]}"
            ;;
        rustup)
            ./dependencies/rustup.sh
            ;;
        vscode)
            ./dependencies/vscode.sh
            ;;
        go-git-prompt)
            ./dependencies/go-git-prompt.sh
            ;;
        shell-utils)
            ./dependencies/shell-utils.sh
            ;;
        web-dev-tools)
            ./dependencies/web-dev-tools.sh
            ;;
        fix-helix-haskell)
            ./dependencies/fix-helix-haskell.sh
            ;;
    esac
done

printf "\nInstall complete 🧉\n"
