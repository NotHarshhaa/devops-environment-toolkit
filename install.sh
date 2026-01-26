#!/bin/bash

# DevOps Environment Toolkit - Enhanced Installation Script
# Author: H A R S H H A A
# License: MIT
# Version: 2.0.0

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
BOLD='\033[1m'
NC='\033[0m' # No Color

# Global variables with consistent naming
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_FILE="$HOME/.devops-toolkit-install.log"
BACKUP_DIR="$HOME/.devops-toolkit-backup"
INSTALL_TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
VERBOSE=false
DRY_RUN=false
SKIP_CONFIRMATION=false
SELECTIVE_INSTALL=false

# Installation flags (consistent naming)
INSTALL_GIT=false
INSTALL_DOCKER=false
INSTALL_K8S=false
INSTALL_TERRAFORM=false
INSTALL_ANSIBLE=false
INSTALL_VSCODE=false
INSTALL_AWS_CLI=false
INSTALL_AZURE_CLI=false

# System information
OS=""
VER=""

# ASCII Art Banner
print_banner() {
    echo -e "${CYAN}"
    cat << "EOF"
    ╔══════════════════════════════════════════════════════════════╗
    ║                                                              ║
    ║    🚀 DevOps Environment Toolkit - Enhanced Installer 🚀     ║
    ║                                                              ║
    ║    Version 2.0.0 - Advanced Features & Error Recovery       ║
    ║                                                              ║
    ╚══════════════════════════════════════════════════════════════╝
EOF
    echo -e "${NC}"
}

# Enhanced logging system
init_logging() {
    mkdir -p "$(dirname "$LOG_FILE")"
    echo "=== DevOps Toolkit Installation Log - $(date) ===" > "$LOG_FILE"
    echo "Script Version: 2.0.0" >> "$LOG_FILE"
    echo "OS: $(uname -s) $(uname -r)" >> "$LOG_FILE"
    echo "User: $(whoami)" >> "$LOG_FILE"
    echo "===============================================" >> "$LOG_FILE"
}

log_to_file() {
    local level="$1"
    local message="$2"
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] [$level] $message" >> "$LOG_FILE"
}

# Progress tracking
PROGRESS_TOTAL=0
PROGRESS_CURRENT=0

init_progress() {
    PROGRESS_TOTAL="$1"
    PROGRESS_CURRENT=0
}

update_progress() {
    PROGRESS_CURRENT=$((PROGRESS_CURRENT + 1))
    local percentage=$((PROGRESS_CURRENT * 100 / PROGRESS_TOTAL))
    printf "\r${BLUE}[PROGRESS]${NC} %d/%d (%d%%) - " "$PROGRESS_CURRENT" "$PROGRESS_TOTAL" "$percentage"
    
    # Create a simple progress bar
    local bar_length=30
    local filled_length=$((percentage * bar_length / 100))
    printf "["
    for ((i=0; i<filled_length; i++)); do printf "█"; done
    for ((i=filled_length; i<bar_length; i++)); do printf "░"; done
    printf "]"
}

# Rollback and cleanup functionality
rollback_installation() {
    log_info "Rolling back installation..."
    
    # Remove installed packages based on what was attempted
    if [[ "$INSTALL_DOCKER" == true ]]; then
        log_info "Removing Docker packages..."
        if [[ "$OS" == "Ubuntu" ]] || [[ "$OS" == "Debian"* ]]; then
            sudo apt-get remove -y docker-ce docker-ce-cli containerd.io docker-compose 2>/dev/null || true
        elif [[ "$OS" == "CentOS"* ]] || [[ "$OS" == "Red Hat"* ]] || [[ "$OS" == "Fedora"* ]]; then
            sudo yum remove -y docker-ce docker-ce-cli containerd.io 2>/dev/null || true
        fi
    fi
    
    if [[ "$INSTALL_K8S" == true ]]; then
        log_info "Removing Kubernetes tools..."
        sudo rm -f /usr/local/bin/kubectl /usr/local/bin/minikube 2>/dev/null || true
    fi
    
    if [[ "$INSTALL_TERRAFORM" == true ]]; then
        log_info "Removing Terraform..."
        sudo rm -f /usr/local/bin/terraform 2>/dev/null || true
    fi
    
    # Remove configuration directories if they were created
    if [[ -d "$HOME/.devops-toolkit" ]]; then
        log_info "Removing configuration directories..."
        rm -rf "$HOME/.devops-toolkit"
    fi
    
    # Restore from backup if available
    if [[ -d "$BACKUP_DIR/$INSTALL_TIMESTAMP" ]]; then
        log_info "Restoring from backup..."
        restore_backup "$INSTALL_TIMESTAMP"
    fi
    
    log_success "Rollback completed"
}

# Cleanup temporary files
cleanup_temp_files() {
    log_debug "Cleaning up temporary files..."
    
    # Remove common temporary files
    rm -f "$HOME/get-docker.sh" 2>/dev/null || true
    rm -f "$HOME/terraform.zip" 2>/dev/null || true
    rm -f "$HOME/kubectl" 2>/dev/null || true
    rm -f "$HOME/minikube-linux-amd64" 2>/dev/null || true
    rm -f "$HOME/terraform" 2>/dev/null || true
    
    log_debug "Temporary files cleaned up"
}

# Enhanced error handler with rollback
error_handler() {
    local exit_code=$?
    local line_number=$1
    local command="$2"
    
    log_error "Error occurred at line $line_number: $command (exit code: $exit_code)"
    log_to_file "ERROR" "Installation failed at line $line_number: $command (exit code: $exit_code)"
    
    if [[ "$exit_code" -ne 0 ]]; then
        echo
        log_error "Installation failed! Check the log file: $LOG_FILE"
        
        # Offer rollback option
        if [[ "$DRY_RUN" != true ]]; then
            echo
            read -p "Do you want to rollback the installation? (y/N): " -n 1 -r
            echo
            if [[ $REPLY =~ ^[Yy]$ ]]; then
                rollback_installation
            fi
        fi
        
        cleanup_temp_files
        log_info "You can try to recover by running: $0 --recover"
        exit "$exit_code"
    fi
}

trap 'error_handler $LINENO "$BASH_COMMAND"' ERR

# Backup and restore functionality
create_backup() {
    log_info "Creating backup of existing configurations..."
    mkdir -p "$BACKUP_DIR/$INSTALL_TIMESTAMP"
    
    # Backup existing configurations
    if [[ -d "$HOME/.devops-toolkit" ]]; then
        cp -r "$HOME/.devops-toolkit" "$BACKUP_DIR/$INSTALL_TIMESTAMP/" 2>/dev/null || true
    fi
    
    # Backup shell configuration files
    for file in ~/.bashrc ~/.zshrc ~/.profile; do
        if [[ -f "$file" ]]; then
            cp "$file" "$BACKUP_DIR/$INSTALL_TIMESTAMP/" 2>/dev/null || true
        fi
    done
    
    log_success "Backup created at: $BACKUP_DIR/$INSTALL_TIMESTAMP"
    log_to_file "INFO" "Backup created at: $BACKUP_DIR/$INSTALL_TIMESTAMP"
}

restore_backup() {
    local backup_path="$1"
    if [[ -z "$backup_path" ]]; then
        # Find the latest backup
        backup_path=$(ls -t "$BACKUP_DIR" 2>/dev/null | head -1)
    fi
    
    if [[ -z "$backup_path" ]] || [[ ! -d "$BACKUP_DIR/$backup_path" ]]; then
        log_error "No backup found to restore"
        return 1
    fi
    
    log_info "Restoring from backup: $backup_path"
    
    # Restore configurations
    if [[ -d "$BACKUP_DIR/$backup_path/.devops-toolkit" ]]; then
        rm -rf "$HOME/.devops-toolkit"
        cp -r "$BACKUP_DIR/$backup_path/.devops-toolkit" "$HOME/"
    fi
    
    # Restore shell configuration files
    for file in bashrc zshrc profile; do
        if [[ -f "$BACKUP_DIR/$backup_path/.$file" ]]; then
            cp "$BACKUP_DIR/$backup_path/.$file" "$HOME/.$file"
        fi
    done
    
    log_success "Backup restored successfully"
    log_to_file "INFO" "Backup restored from: $backup_path"
}

# System validation and compatibility checks
validate_system() {
    log_info "Validating system compatibility..."
    
    # Check available disk space (need at least 5GB)
    local available_space=$(df "$HOME" | awk 'NR==2 {print $4}')
    local required_space=5242880  # 5GB in KB
    
    if [[ "$available_space" -lt "$required_space" ]]; then
        log_error "Insufficient disk space. Need at least 5GB, have $(($available_space / 1024 / 1024))GB"
        return 1
    fi
    
    # Check available memory (need at least 4GB)
    if command -v free >/dev/null 2>&1; then
        local available_memory=$(free -m | awk 'NR==2{print $7}')
        if [[ "$available_memory" -lt 4096 ]]; then
            log_warning "Low available memory: ${available_memory}MB. Recommended: 4GB+"
        fi
    elif command -v vm_stat >/dev/null 2>&1; then
        # macOS memory check
        local page_size=$(vm_stat | grep "page size" | awk '{print $8}')
        local free_pages=$(vm_stat | grep "Pages free" | awk '{print $3}' | sed 's/\.//')
        local available_memory=$((free_pages * page_size / 1024 / 1024))
        if [[ "$available_memory" -lt 4096 ]]; then
            log_warning "Low available memory: ${available_memory}MB. Recommended: 4GB+"
        fi
    else
        log_warning "Cannot determine available memory"
    fi
    
    # Check internet connectivity
    log_info "Checking internet connectivity..."
    if command -v curl >/dev/null 2>&1; then
        if ! curl -s --connect-timeout 5 https://www.google.com > /dev/null 2>&1; then
            log_warning "No internet connection detected. Some installations may fail."
            log_info "Continuing with installation - some tools may need manual installation"
        fi
    elif command -v wget >/dev/null 2>&1; then
        if ! wget -q --spider --timeout=5 https://www.google.com 2>&1; then
            log_warning "No internet connection detected. Some installations may fail."
            log_info "Continuing with installation - some tools may need manual installation"
        fi
    elif command -v ping >/dev/null 2>&1; then
        if ! ping -c 1 -W 2 8.8.8.8 &>/dev/null; then
            log_warning "No internet connection detected. Some installations may fail."
            log_info "Continuing with installation - some tools may need manual installation"
        fi
    else
        log_warning "Cannot verify internet connectivity. Proceeding with installation."
    fi
    
    # Check if running in a supported environment
    if [[ -n "$WSL_DISTRO_NAME" ]]; then
        log_info "WSL environment detected: $WSL_DISTRO_NAME"
    elif [[ -n "$DOCKER_CONTAINER" ]]; then
        log_warning "Running inside Docker container. Some features may be limited."
    fi
    
    log_success "System validation completed"
    log_to_file "INFO" "System validation passed"
}

# Input validation functions
validate_input() {
    local input="$1"
    local pattern="$2"
    local description="$3"
    
    if [[ -z "$input" ]]; then
        log_error "Empty input not allowed for $description"
        return 1
    fi
    
    if [[ -n "$pattern" ]] && [[ ! "$input" =~ $pattern ]]; then
        log_error "Invalid input format for $description: $input"
        return 1
    fi
    
    # Check for potentially dangerous characters
    if [[ "$input" =~ [;&|`$(){}\[\]] ]]; then
        log_error "Potentially dangerous characters detected in $description"
        return 1
    fi
    
    return 0
}

sanitize_path() {
    local path="$1"
    # Remove potentially dangerous characters and resolve to absolute path
    echo "$path" | sed 's/[;&|`$(){}\[\]]//g' | sed 's|\.|/|g'
}

# Version checking and update mechanisms
get_latest_version() {
    local tool_name="$1"
    local current_version="$2"
    local version_url="$3"
    
    log_debug "Checking for latest version of $tool_name..."
    
    if [[ -z "$version_url" ]]; then
        log_debug "No version URL provided for $tool_name"
        return 0
    fi
    
    local latest_version
    if command -v curl >/dev/null 2>&1; then
        latest_version=$(curl -fsSL "$version_url" 2>/dev/null | head -1)
    elif command -v wget >/dev/null 2>&1; then
        latest_version=$(wget -qO- "$version_url" 2>/dev/null | head -1)
    else
        log_warning "Cannot check for updates - neither curl nor wget available"
        return 0
    fi
    
    if [[ -z "$latest_version" ]]; then
        log_debug "Could not retrieve latest version for $tool_name"
        return 0
    fi
    
    # Clean version string (remove 'v' prefix if present)
    latest_version=$(echo "$latest_version" | sed 's/^v//')
    current_version=$(echo "$current_version" | sed 's/^v//')
    
    if [[ "$current_version" != "$latest_version" ]]; then
        log_info "$tool_name update available: $current_version → $latest_version"
        log_to_file "INFO" "$tool_name update available: $current_version → $latest_version"
    else
        log_debug "$tool_name is up to date: $current_version"
    fi
}

# Version comparison function
version_compare() {
    local version1="$1"
    local version2="$2"
    
    if [[ "$version1" == "$version2" ]]; then
        return 0  # Equal
    fi
    
    # Split versions into arrays
    IFS='.' read -ra v1_parts <<< "$version1"
    IFS='.' read -ra v2_parts <<< "$version2"
    
    # Compare each part
    for ((i=0; i<${#v1_parts[@]} || i<${#v2_parts[@]}; i++)); do
        local v1_part=${v1_parts[i]:-0}
        local v2_part=${v2_parts[i]:-0}
        
        if ((v1_part > v2_part)); then
            return 1  # version1 > version2
        elif ((v1_part < v2_part)); then
            return 2  # version1 < version2
        fi
    done
    
    return 0  # Equal
}

# Enhanced logging functions with file logging
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
    log_to_file "INFO" "$1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
    log_to_file "SUCCESS" "$1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
    log_to_file "WARNING" "$1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
    log_to_file "ERROR" "$1"
}

log_debug() {
    if [[ "$VERBOSE" == true ]]; then
        echo -e "${PURPLE}[DEBUG]${NC} $1"
        log_to_file "DEBUG" "$1"
    fi
}

# Command line argument parsing
parse_arguments() {
    while [[ $# -gt 0 ]]; do
        case $1 in
            --verbose|-v)
                VERBOSE=true
                shift
                ;;
            --dry-run|-d)
                DRY_RUN=true
                shift
                ;;
            --skip-confirmation|-y)
                SKIP_CONFIRMATION=true
                shift
                ;;
            --selective|-s)
                SELECTIVE_INSTALL=true
                shift
                ;;
            --recover|-r)
                restore_backup
                exit 0
                ;;
            --help|-h)
                show_help
                exit 0
                ;;
            --version)
                echo "DevOps Environment Toolkit Installer v2.0.0"
                exit 0
                ;;
            *)
                log_error "Unknown option: $1"
                show_help
                exit 1
                ;;
        esac
    done
}

show_help() {
    echo -e "${BOLD}DevOps Environment Toolkit - Enhanced Installer${NC}"
    echo
    echo -e "${CYAN}Usage:${NC} $0 [OPTIONS]"
    echo
    echo -e "${CYAN}Options:${NC}"
    echo -e "  ${YELLOW}-v, --verbose${NC}           Enable verbose output"
    echo -e "  ${YELLOW}-d, --dry-run${NC}           Show what would be installed without actually installing"
    echo -e "  ${YELLOW}-y, --skip-confirmation${NC} Skip confirmation prompts"
    echo -e "  ${YELLOW}-s, --selective${NC}          Enable selective installation menu"
    echo -e "  ${YELLOW}-r, --recover${NC}            Restore from backup"
    echo -e "  ${YELLOW}-h, --help${NC}               Show this help message"
    echo -e "  ${YELLOW}--version${NC}                 Show version information"
    echo
    echo -e "${CYAN}Examples:${NC}"
    echo -e "  ${YELLOW}$0${NC}                       # Standard installation"
    echo -e "  ${YELLOW}$0 --verbose --selective${NC} # Verbose selective installation"
    echo -e "  ${YELLOW}$0 --dry-run${NC}             # Preview installation"
    echo -e "  ${YELLOW}$0 --recover${NC}             # Restore from backup"
}

# Interactive menu system
show_interactive_menu() {
    echo
    echo -e "${BOLD}${CYAN}Selective Installation Menu${NC}"
    echo -e "${YELLOW}Choose which tools to install:${NC}"
    echo
    
    # Define installation options
    declare -A install_options=(
        ["1"]="Git"
        ["2"]="Docker & Docker Compose"
        ["3"]="Kubernetes (kubectl + Minikube)"
        ["4"]="Terraform"
        ["5"]="Ansible"
        ["6"]="VS Code"
        ["7"]="AWS CLI"
        ["8"]="Azure CLI"
        ["9"]="All Tools (Full Installation)"
        ["0"]="Exit"
    )
    
    # Show menu options
    for key in "${!install_options[@]}"; do
        echo -e "  ${YELLOW}$key)${NC} ${install_options[$key]}"
    done
    
    echo
    while true; do
        read -p "Enter your choice (comma-separated for multiple): " -r choices
        
        # Validate input
        if ! validate_input "$choices" "^[0-9, ]+$" "menu choices"; then
            echo -e "${RED}Invalid input. Please enter numbers only (e.g., 1,2,3 or 9).${NC}"
            continue
        fi
        
        # Process choices
        IFS=',' read -ra choice_array <<< "$choices"
        local valid_choices=true
        
        for choice in "${choice_array[@]}"; do
            choice=$(echo "$choice" | xargs) # trim whitespace
            case "$choice" in
                "1") INSTALL_GIT=true ;;
                "2") INSTALL_DOCKER=true ;;
                "3") INSTALL_K8S=true ;;
                "4") INSTALL_TERRAFORM=true ;;
                "5") INSTALL_ANSIBLE=true ;;
                "6") INSTALL_VSCODE=true ;;
                "7") INSTALL_AWS_CLI=true ;;
                "8") INSTALL_AZURE_CLI=true ;;
                "9") 
                    INSTALL_GIT=true
                    INSTALL_DOCKER=true
                    INSTALL_K8S=true
                    INSTALL_TERRAFORM=true
                    INSTALL_ANSIBLE=true
                    INSTALL_VSCODE=true
                    INSTALL_AWS_CLI=true
                    INSTALL_AZURE_CLI=true
                    ;;
                "0") 
                    log_info "Installation cancelled by user"
                    exit 0
                    ;;
                *) 
                    log_warning "Invalid choice: $choice"
                    valid_choices=false
                    ;;
            esac
        done
        
        if [[ "$valid_choices" == true ]]; then
            break
        else
            echo -e "${RED}Some choices were invalid. Please try again.${NC}"
        fi
    done
}


# Confirmation prompt with enhanced options
confirm_installation() {
    if [[ "$SKIP_CONFIRMATION" == true ]]; then
        return 0
    fi
    
    echo
    echo -e "${BOLD}${YELLOW}Installation Summary${NC}"
    echo -e "${CYAN}The following tools will be installed:${NC}"
    
    # Show what will be installed
    if [[ "$INSTALL_GIT" == true ]]; then echo -e "  ${GREEN}✓${NC} Git"; fi
    if [[ "$INSTALL_DOCKER" == true ]]; then echo -e "  ${GREEN}✓${NC} Docker & Docker Compose"; fi
    if [[ "$INSTALL_K8S" == true ]]; then echo -e "  ${GREEN}✓${NC} Kubernetes (kubectl + Minikube)"; fi
    if [[ "$INSTALL_TERRAFORM" == true ]]; then echo -e "  ${GREEN}✓${NC} Terraform"; fi
    if [[ "$INSTALL_ANSIBLE" == true ]]; then echo -e "  ${GREEN}✓${NC} Ansible"; fi
    if [[ "$INSTALL_VSCODE" == true ]]; then echo -e "  ${GREEN}✓${NC} VS Code"; fi
    if [[ "$INSTALL_AWS_CLI" == true ]]; then echo -e "  ${GREEN}✓${NC} AWS CLI"; fi
    if [[ "$INSTALL_AZURE_CLI" == true ]]; then echo -e "  ${GREEN}✓${NC} Azure CLI"; fi
    
    echo
    echo -e "${CYAN}Installation options:${NC}"
    echo -e "  ${YELLOW}•${NC} Log file: $LOG_FILE"
    echo -e "  ${YELLOW}•${NC} Backup: $BACKUP_DIR/$INSTALL_TIMESTAMP"
    echo -e "  ${YELLOW}•${NC} Verbose: $VERBOSE"
    echo -e "  ${YELLOW}•${NC} Dry run: $DRY_RUN"
    
    echo
    while true; do
        read -p "Do you want to proceed with the installation? (y/N): " -n 1 -r
        echo
        
        # Validate input
        if [[ -z "$REPLY" ]]; then
            REPLY="n"
        fi
        
        if [[ "$REPLY" =~ ^[Yy]$ ]]; then
            break
        elif [[ "$REPLY" =~ ^[Nn]$ ]] || [[ "$REPLY" == "n" ]]; then
            log_info "Installation cancelled by user"
            exit 0
        else
            echo -e "${RED}Invalid input. Please enter 'y' or 'n'.${NC}"
        fi
    done
}

# Check if running as root
check_root() {
    if [[ $EUID -eq 0 ]]; then
        log_warning "Running as root. This is not recommended for security reasons."
        if [[ "$SKIP_CONFIRMATION" != true ]]; then
            read -p "Do you want to continue? (y/N): " -n 1 -r
            echo
            if [[ ! $REPLY =~ ^[Yy]$ ]]; then
                log_info "Installation cancelled."
                exit 1
            fi
        fi
    fi
}

# Detect OS
detect_os() {
    if [[ "$OSTYPE" == "linux-gnu"* ]]; then
        if [ -f /etc/os-release ]; then
            . /etc/os-release
            OS=$NAME
            VER=$VERSION_ID
        elif type lsb_release >/dev/null 2>&1; then
            OS=$(lsb_release -si)
            VER=$(lsb_release -sr)
        else
            OS=$(uname -s)
            VER=$(uname -r)
        fi
    elif [[ "$OSTYPE" == "darwin"* ]]; then
        OS="macOS"
        VER=$(sw_vers -productVersion)
    else
        log_error "Unsupported operating system: $OSTYPE"
        exit 1
    fi
    
    log_info "Detected OS: $OS $VER"
}

# Check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Secure download function with verification
secure_download() {
    local url="$1"
    local output="$2"
    local description="$3"
    
    log_debug "Downloading: $url"
    
    # Use curl with security options
    if command -v curl >/dev/null 2>&1; then
        curl_options=(
            "--silent"
            "--show-error"
            "--fail"
            "--location"
            "--retry 3"
            "--retry-delay 2"
            "--connect-timeout 10"
            "--max-time 300"
            "--tlsv1.2"
            "--proto =https"
        )
        
        if ! curl "${curl_options[@]}" "$url" -o "$output"; then
            log_error "Failed to download $description"
            return 1
        fi
    elif command -v wget >/dev/null 2>&1; then
        wget_options=(
            "--quiet"
            "--no-check-certificate"  # Note: wget may need this for some sites
            "--timeout=10"
            "--tries=3"
            "--secure-protocol=TLSv1_2"
        )
        
        if ! wget "${wget_options[@]}" "$url" -O "$output"; then
            log_error "Failed to download $description"
            return 1
        fi
    else
        log_error "Neither curl nor wget available for download"
        return 1
    fi
    
    # Verify file exists and has content
    if [[ ! -f "$output" ]] || [[ ! -s "$output" ]]; then
        log_error "Downloaded file is empty or missing: $output"
        return 1
    fi
    
    log_success "Successfully downloaded $description"
    return 0
}

# Verify file checksum if provided
verify_checksum() {
    local file="$1"
    local expected_checksum="$2"
    local algorithm="${3:-sha256}"
    
    if [[ -z "$expected_checksum" ]]; then
        log_debug "No checksum provided for verification"
        return 0
    fi
    
    log_debug "Verifying $algorithm checksum for $file"
    
    case "$algorithm" in
        "sha256")
            if command -v sha256sum >/dev/null 2>&1; then
                local actual_checksum=$(sha256sum "$file" | cut -d' ' -f1)
            elif command -v shasum >/dev/null 2>&1; then
                local actual_checksum=$(shasum -a 256 "$file" | cut -d' ' -f1)
            else
                log_warning "Checksum verification not available (sha256sum/shasum not found)"
                return 0
            fi
            ;;
        "sha1")
            if command -v sha1sum >/dev/null 2>&1; then
                local actual_checksum=$(sha1sum "$file" | cut -d' ' -f1)
            elif command -v shasum >/dev/null 2>&1; then
                local actual_checksum=$(shasum -a 1 "$file" | cut -d' ' -f1)
            else
                log_warning "Checksum verification not available (sha1sum/shasum not found)"
                return 0
            fi
            ;;
        *)
            log_error "Unsupported checksum algorithm: $algorithm"
            return 1
            ;;
    esac
    
    if [[ "$actual_checksum" == "$expected_checksum" ]]; then
        log_success "Checksum verification passed"
        return 0
    else
        log_error "Checksum verification failed: expected $expected_checksum, got $actual_checksum"
        return 1
    fi
}
run_command() {
    local command="$1"
    local description="$2"
    
    if [[ "$DRY_RUN" == true ]]; then
        log_info "[DRY RUN] Would execute: $command"
        log_debug "Description: $description"
        return 0
    fi
    
    log_debug "Executing: $command"
    if bash -c "$command"; then
        log_success "$description"
        return 0
    else
        local exit_code=$?
        log_error "Failed to execute: $command (exit code: $exit_code)"
        return $exit_code
    fi
}

# Install package manager dependencies
install_package_manager() {
    log_info "Setting up package manager..."
    update_progress
    
    if [[ "$OS" == "Ubuntu" ]] || [[ "$OS" == "Debian"* ]]; then
        run_command "sudo apt-get update" "Updated package lists"
        run_command "sudo apt-get install -y curl wget git unzip jq tree htop vim nano" "Installed essential packages"
    elif [[ "$OS" == "CentOS"* ]] || [[ "$OS" == "Red Hat"* ]] || [[ "$OS" == "Fedora"* ]]; then
        run_command "sudo yum update -y" "Updated package lists"
        run_command "sudo yum install -y curl wget git unzip jq tree htop vim nano" "Installed essential packages"
    elif [[ "$OS" == "macOS" ]]; then
        if ! command_exists brew; then
            log_info "Installing Homebrew..."
            run_command '/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"' "Installed Homebrew"
        fi
        run_command "brew install curl wget git jq tree htop vim nano" "Installed essential packages via Homebrew"
    else
        log_warning "Unknown OS. Please install curl, wget, git, unzip, jq, tree, and htop manually."
    fi
}

# Install Docker
install_docker() {
    if command_exists docker; then
        local docker_version=$(docker --version 2>/dev/null | grep -oE '\d+\.\d+\.\d+' | head -1)
        log_info "Docker is already installed (version: ${docker_version:-unknown})"
        
        # Check for updates (Docker doesn't have a simple version API, so we'll just note current version)
        log_to_file "INFO" "Docker version: ${docker_version:-unknown}"
        return
    fi
    
    log_info "Installing Docker..."
    
    if [[ "$OS" == "Ubuntu" ]] || [[ "$OS" == "Debian"* ]]; then
        # Remove old versions
        run_command "sudo apt-get remove -y docker docker-engine docker.io containerd runc 2>/dev/null || true" "Removed old Docker versions"
        
        # Install Docker using official script with verification
        if ! curl -fsSL https://get.docker.com -o get-docker.sh; then
            log_error "Failed to download Docker installation script"
            return 1
        fi
        
        # Verify script integrity (basic check)
        if ! grep -q "Docker Installation Script" get-docker.sh; then
            log_error "Docker installation script verification failed"
            rm -f get-docker.sh
            return 1
        fi
        
        if ! run_command "sudo sh get-docker.sh" "Installed Docker"; then
            rm -f get-docker.sh
            return 1
        fi
        
        run_command "sudo usermod -aG docker $USER" "Added user to docker group"
        rm -f get-docker.sh
        
    elif [[ "$OS" == "CentOS"* ]] || [[ "$OS" == "Red Hat"* ]] || [[ "$OS" == "Fedora"* ]]; then
        run_command "sudo yum install -y yum-utils" "Installed yum-utils"
        run_command "sudo yum-config-manager --add-repo https://download.docker.com/linux/centos/docker-ce.repo" "Added Docker repository"
        run_command "sudo yum install -y docker-ce docker-ce-cli containerd.io" "Installed Docker"
        run_command "sudo systemctl start docker" "Started Docker service"
        run_command "sudo systemctl enable docker" "Enabled Docker service"
        run_command "sudo usermod -aG docker $USER" "Added user to docker group"
        
    elif [[ "$OS" == "macOS" ]]; then
        run_command "brew install --cask docker" "Installed Docker Desktop via Homebrew"
        log_warning "Please start Docker Desktop manually after installation"
    else
        log_error "Unsupported OS for Docker installation"
        return 1
    fi
    
    log_success "Docker installed successfully"
}

# Install Docker Compose
install_docker_compose() {
    if command_exists docker-compose; then
        local compose_version=$(docker-compose --version 2>/dev/null | grep -oE '\d+\.\d+\.\d+' | head -1)
        log_info "Docker Compose is already installed (version: ${compose_version:-unknown})"
        return
    fi
    
    log_info "Installing Docker Compose..."
    
    if [[ "$OS" == "macOS" ]]; then
        run_command "brew install docker-compose" "Installed Docker Compose via Homebrew"
    else
        log_debug "Downloading latest Docker Compose..."
        local compose_url="https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)"
        
        if ! sudo curl -fsSL "$compose_url" -o /usr/local/bin/docker-compose; then
            log_error "Failed to download Docker Compose"
            return 1
        fi
        
        run_command "sudo chmod +x /usr/local/bin/docker-compose" "Made Docker Compose executable"
        
        # Verify installation
        if ! command_exists docker-compose; then
            log_error "Docker Compose installation verification failed"
            return 1
        fi
    fi
    
    log_success "Docker Compose installed successfully"
}

# Install Git
install_git() {
    if command_exists git; then
        local git_version=$(git --version 2>/dev/null | grep -oE '\d+\.\d+\.\d+' | head -1)
        log_info "Git is already installed (version: ${git_version:-unknown})"
        
        # Check for updates
        get_latest_version "Git" "$git_version" "https://api.github.com/repos/git/git/releases/latest"
        return
    fi
    
    log_info "Installing Git..."
    
    if [[ "$OS" == "macOS" ]]; then
        run_command "brew install git" "Installed Git via Homebrew"
    else
        run_command "sudo apt-get install -y git || sudo yum install -y git" "Installed Git via package manager"
    fi
    
    # Configure Git with helpful aliases
    log_info "Configuring Git aliases..."
    git config --global alias.st status
    git config --global alias.co checkout
    git config --global alias.br branch
    git config --global alias.ci commit
    git config --global alias.unstage 'reset HEAD --'
    git config --global alias.last 'log -1 HEAD'
    git config --global alias.visual '!gitk'
    git config --global alias.lg "log --color --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit"
    
    log_success "Git configured successfully"
}

# Install Terraform (basic version for learning)
install_terraform() {
    if command_exists terraform; then
        local tf_version=$(terraform --version 2>/dev/null | head -1 | grep -oE '\d+\.\d+\.\d+' | head -1)
        log_info "Terraform is already installed (version: ${tf_version:-unknown})"
        return
    fi
    
    log_info "Installing Terraform..."
    
    if [[ "$OS" == "macOS" ]]; then
        run_command "brew install terraform" "Installed Terraform via Homebrew"
    else
        local TERRAFORM_VERSION="1.7.0"
        local terraform_url="https://releases.hashicorp.com/terraform/${TERRAFORM_VERSION}/terraform_${TERRAFORM_VERSION}_linux_amd64.zip"
        local terraform_zip="terraform_${TERRAFORM_VERSION}_linux_amd64.zip"
        
        log_debug "Downloading Terraform version $TERRAFORM_VERSION..."
        
        if ! secure_download "$terraform_url" "$terraform_zip" "Terraform"; then
            return 1
        fi
        
        # Extract and install
        if ! unzip -q "$terraform_zip"; then
            log_error "Failed to extract Terraform archive"
            rm -f "$terraform_zip"
            return 1
        fi
        
        if ! run_command "sudo mv terraform /usr/local/bin/" "Moved Terraform to /usr/local/bin"; then
            rm -f terraform "$terraform_zip"
            return 1
        fi
        
        run_command "sudo chmod +x /usr/local/bin/terraform" "Made Terraform executable"
        rm -f "$terraform_zip"
        
        # Verify installation
        if ! command_exists terraform; then
            log_error "Terraform installation verification failed"
            return 1
        fi
    fi
    
    log_success "Terraform installed successfully"
}

# Install kubectl
install_kubectl() {
    if command_exists kubectl; then
        local kubectl_version=$(kubectl version --client 2>/dev/null | grep -oE 'GitVersion:"v\K[^"]+' | head -1)
        log_info "kubectl is already installed (version: ${kubectl_version:-unknown})"
        return
    fi
    
    log_info "Installing kubectl..."
    
    if [[ "$OS" == "macOS" ]]; then
        run_command "brew install kubectl" "Installed kubectl via Homebrew"
    else
        log_debug "Fetching latest kubectl version..."
        local KUBECTL_VERSION=$(curl -L -s https://dl.k8s.io/release/stable.txt 2>/dev/null || echo "v1.29.0")
        local kubectl_url="https://dl.k8s.io/release/${KUBECTL_VERSION}/bin/linux/amd64/kubectl"
        
        if ! secure_download "$kubectl_url" "kubectl" "kubectl"; then
            return 1
        fi
        
        if ! run_command "sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl" "Installed kubectl to /usr/local/bin"; then
            rm -f kubectl
            return 1
        fi
        
        rm -f kubectl
        
        # Verify installation
        if ! command_exists kubectl; then
            log_error "kubectl installation verification failed"
            return 1
        fi
    fi
    
    log_success "kubectl installed successfully"
}

# Install Minikube
install_minikube() {
    if command_exists minikube; then
        log_info "Minikube is already installed"
        return
    fi
    
    log_info "Installing Minikube..."
    
    if [[ "$OS" == "macOS" ]]; then
        run_command "brew install minikube" "Installed Minikube via Homebrew"
    else
        local minikube_url="https://storage.googleapis.com/minikube/releases/latest/minikube-linux-amd64"
        
        if ! secure_download "$minikube_url" "minikube-linux-amd64" "Minikube"; then
            return 1
        fi
        
        if ! run_command "sudo install minikube-linux-amd64 /usr/local/bin/minikube" "Installed Minikube to /usr/local/bin"; then
            rm -f minikube-linux-amd64
            return 1
        fi
        
        rm -f minikube-linux-amd64
        
        # Verify installation
        if ! command_exists minikube; then
            log_error "Minikube installation verification failed"
            return 1
        fi
    fi
    
    log_success "Minikube installed successfully"
}

# Install Ansible
install_ansible() {
    if command_exists ansible; then
        log_info "Ansible is already installed"
        return
    fi
    
    log_info "Installing Ansible..."
    
    if [[ "$OS" == "macOS" ]]; then
        brew install ansible
    else
        sudo apt-get update
        sudo apt-get install -y ansible || sudo yum install -y ansible
    fi
    
    log_success "Ansible installed successfully"
}

# Install AWS CLI
install_aws_cli() {
    if command_exists aws; then
        log_info "AWS CLI is already installed"
        return
    fi
    
    log_info "Installing AWS CLI..."
    
    if [[ "$OS" == "macOS" ]]; then
        brew install awscli
    else
        curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
        unzip awscliv2.zip
        sudo ./aws/install
        rm -rf aws awscliv2.zip
    fi
    
    log_success "AWS CLI installed successfully"
}

# Install Azure CLI
install_azure_cli() {
    if command_exists az; then
        log_info "Azure CLI is already installed"
        return
    fi
    
    log_info "Installing Azure CLI..."
    
    if [[ "$OS" == "macOS" ]]; then
        brew install azure-cli
    else
        curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash
    fi
    
    log_success "Azure CLI installed successfully"
}


# Create configuration directories
create_config_dirs() {
    log_info "Creating configuration directories..."
    
    mkdir -p ~/.devops-toolkit/{configs,templates,scripts,examples}
    mkdir -p ~/.devops-toolkit/configs/{docker,terraform,ansible,vscode}
    mkdir -p ~/.devops-toolkit/templates/{basic-web-app,microservices,infrastructure}
    mkdir -p ~/.devops-toolkit/scripts
    mkdir -p ~/.devops-toolkit/examples
    
    log_success "Configuration directories created"
}

# Install VS Code (if not already installed)
install_vscode() {
    if command_exists code; then
        log_info "VS Code is already installed"
        return
    fi
    
    log_info "Installing VS Code..."
    
    if [[ "$OS" == "macOS" ]]; then
        brew install --cask visual-studio-code
    elif [[ "$OS" == "Ubuntu" ]] || [[ "$OS" == "Debian"* ]]; then
        wget -qO- https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor > packages.microsoft.gpg
        sudo install -o root -g root -m 644 packages.microsoft.gpg /etc/apt/trusted.gpg.d/
        sudo sh -c 'echo "deb [arch=amd64,arm64,armhf signed-by=/etc/apt/trusted.gpg.d/packages.microsoft.gpg] https://packages.microsoft.com/repos/code stable main" > /etc/apt/sources.list.d/vscode.list'
        sudo apt-get update
        sudo apt-get install -y code
        rm -f packages.microsoft.gpg
    else
        log_warning "Please install VS Code manually for your OS"
    fi
    
    log_success "VS Code installed successfully"
}

# Post-installation health checks
run_health_checks() {
    log_info "Running post-installation health checks..."
    
    local checks_passed=0
    local total_checks=0
    
    # Check Git
    if [[ "$INSTALL_GIT" == true ]]; then
        total_checks=$((total_checks + 1))
        if command_exists git && git --version &>/dev/null; then
            log_success "Git is working correctly"
            checks_passed=$((checks_passed + 1))
        else
            log_error "Git health check failed"
        fi
    fi
    
    # Check Docker
    if [[ "$INSTALL_DOCKER" == true ]]; then
        total_checks=$((total_checks + 1))
        if command_exists docker && docker --version &>/dev/null; then
            log_success "Docker is working correctly"
            checks_passed=$((checks_passed + 1))
        else
            log_error "Docker health check failed"
        fi
    fi
    
    # Check kubectl
    if [[ "$INSTALL_K8S" == true ]]; then
        total_checks=$((total_checks + 1))
        if command_exists kubectl && kubectl version --client &>/dev/null; then
            log_success "kubectl is working correctly"
            checks_passed=$((checks_passed + 1))
        else
            log_error "kubectl health check failed"
        fi
    fi
    
    # Check Minikube
    if [[ "$INSTALL_K8S" == true ]]; then
        total_checks=$((total_checks + 1))
        if command_exists minikube && minikube version &>/dev/null; then
            log_success "Minikube is working correctly"
            checks_passed=$((checks_passed + 1))
        else
            log_error "Minikube health check failed"
        fi
    fi
    
    # Check Terraform
    if [[ "$INSTALL_TERRAFORM" == true ]]; then
        total_checks=$((total_checks + 1))
        if command_exists terraform && terraform --version &>/dev/null; then
            log_success "Terraform is working correctly"
            checks_passed=$((checks_passed + 1))
        else
            log_error "Terraform health check failed"
        fi
    fi
    
    # Check Ansible
    if [[ "$INSTALL_ANSIBLE" == true ]]; then
        total_checks=$((total_checks + 1))
        if command_exists ansible && ansible --version &>/dev/null; then
            log_success "Ansible is working correctly"
            checks_passed=$((checks_passed + 1))
        else
            log_error "Ansible health check failed"
        fi
    fi
    
    # Check AWS CLI
    if [[ "$INSTALL_AWS_CLI" == true ]]; then
        total_checks=$((total_checks + 1))
        if command_exists aws && aws --version &>/dev/null; then
            log_success "AWS CLI is working correctly"
            checks_passed=$((checks_passed + 1))
        else
            log_error "AWS CLI health check failed"
        fi
    fi
    
    # Check Azure CLI
    if [[ "$INSTALL_AZURE_CLI" == true ]]; then
        total_checks=$((total_checks + 1))
        if command_exists az && az --version &>/dev/null; then
            log_success "Azure CLI is working correctly"
            checks_passed=$((checks_passed + 1))
        else
            log_error "Azure CLI health check failed"
        fi
    fi
    
    # Summary
    echo
    log_info "Health check summary: $checks_passed/$total_checks checks passed"
    
    if [[ "$checks_passed" -eq "$total_checks" ]]; then
        log_success "All health checks passed!"
        return 0
    else
        log_warning "Some health checks failed. Check the log file for details."
        return 1
    fi
}

# Generate installation report
generate_report() {
    local report_file="$HOME/.devops-toolkit-install-report-$INSTALL_TIMESTAMP.txt"
    
    log_info "Generating installation report..."
    
    cat > "$report_file" << EOF
DevOps Environment Toolkit - Installation Report
===============================================
Installation Date: $(date)
Script Version: 2.0.0
OS: $OS $VER
User: $(whoami)
Installation Mode: $([ "$DRY_RUN" == true ] && echo "Dry Run" || echo "Live Installation")

Installed Tools:
EOF
    
    if [[ "$INSTALL_GIT" == true ]]; then echo "- Git" >> "$report_file"; fi
    if [[ "$INSTALL_DOCKER" == true ]]; then echo "- Docker & Docker Compose" >> "$report_file"; fi
    if [[ "$INSTALL_K8S" == true ]]; then echo "- Kubernetes (kubectl + Minikube)" >> "$report_file"; fi
    if [[ "$INSTALL_TERRAFORM" == true ]]; then echo "- Terraform" >> "$report_file"; fi
    if [[ "$INSTALL_ANSIBLE" == true ]]; then echo "- Ansible" >> "$report_file"; fi
    if [[ "$INSTALL_VSCODE" == true ]]; then echo "- VS Code" >> "$report_file"; fi
    if [[ "$INSTALL_AWS_CLI" == true ]]; then echo "- AWS CLI" >> "$report_file"; fi
    if [[ "$INSTALL_AZURE_CLI" == true ]]; then echo "- Azure CLI" >> "$report_file"; fi
    
    cat >> "$report_file" << EOF

Configuration Files:
- Log file: $LOG_FILE
- Backup: $BACKUP_DIR/$INSTALL_TIMESTAMP
- Config directory: ~/.devops-toolkit

Next Steps:
1. Restart your terminal or run: source ~/.bashrc
2. Run verification script: ./verify.sh
3. Start Docker: sudo systemctl start docker (Linux) or start Docker Desktop (macOS)
4. Configure your tools: Check the configs/ directory
5. Explore templates: Check the templates/ directory

For support and updates, visit: https://github.com/your-repo/devops-environment-toolkit
EOF
    
    log_success "Installation report generated: $report_file"
}

# Main installation function
main() {
    # Parse command line arguments
    parse_arguments "$@"
    
    # Initialize logging
    init_logging
    
    print_banner
    
    log_info "Starting DevOps Environment Toolkit installation..."
    log_to_file "INFO" "Installation started with options: VERBOSE=$VERBOSE, DRY_RUN=$DRY_RUN, SELECTIVE=$SELECTIVE_INSTALL"
    
    # System validation
    if ! validate_system; then
        log_error "System validation failed. Please check the requirements."
        exit 1
    fi
    
    # Create backup
    if [[ "$DRY_RUN" != true ]]; then
        create_backup
    fi
    
    # Check root privileges
    check_root
    
    # Detect OS
    detect_os
    
    # Show interactive menu if selective install is enabled
    if [[ "$SELECTIVE_INSTALL" == true ]]; then
        show_interactive_menu
    else
        # Default to full installation
        INSTALL_GIT=true
        INSTALL_DOCKER=true
        INSTALL_K8S=true
        INSTALL_TERRAFORM=true
        INSTALL_ANSIBLE=true
        INSTALL_VSCODE=true
        INSTALL_AWS_CLI=true
        INSTALL_AZURE_CLI=true
    fi
    
    # Confirm installation
    confirm_installation
    
    # Calculate total steps for progress tracking
    local total_steps=0
    [[ "$INSTALL_GIT" == true ]] && total_steps=$((total_steps + 1))
    [[ "$INSTALL_DOCKER" == true ]] && total_steps=$((total_steps + 2))  # Docker + Docker Compose
    [[ "$INSTALL_K8S" == true ]] && total_steps=$((total_steps + 2))  # kubectl + Minikube
    [[ "$INSTALL_TERRAFORM" == true ]] && total_steps=$((total_steps + 1))
    [[ "$INSTALL_ANSIBLE" == true ]] && total_steps=$((total_steps + 1))
    [[ "$INSTALL_VSCODE" == true ]] && total_steps=$((total_steps + 1))
    [[ "$INSTALL_AWS_CLI" == true ]] && total_steps=$((total_steps + 1))
    [[ "$INSTALL_AZURE_CLI" == true ]] && total_steps=$((total_steps + 1))
    total_steps=$((total_steps + 3)) # package manager, configs, health checks
    
    init_progress "$total_steps"
    
    # Update package lists
    install_package_manager
    
    # Install development tools
    if [[ "$INSTALL_GIT" == true ]]; then
        install_git
        update_progress
    fi
    
    # Install containerization tools
    if [[ "$INSTALL_DOCKER" == true ]]; then
        install_docker
        update_progress
        install_docker_compose
        update_progress
    fi
    
    # Install infrastructure tools
    if [[ "$INSTALL_K8S" == true ]]; then
        install_kubectl
        update_progress
        install_minikube
        update_progress
    fi
    
    if [[ "$INSTALL_TERRAFORM" == true ]]; then
        install_terraform
        update_progress
    fi
    
    if [[ "$INSTALL_ANSIBLE" == true ]]; then
        install_ansible
        update_progress
    fi
    
    # Install cloud CLIs
    if [[ "$INSTALL_AWS_CLI" == true ]]; then
        install_aws_cli
        update_progress
    fi
    
    if [[ "$INSTALL_AZURE_CLI" == true ]]; then
        install_azure_cli
        update_progress
    fi
    
    # Install development tools
    if [[ "$INSTALL_VSCODE" == true ]]; then
        install_vscode
        update_progress
    fi
    
    # Create configuration structure
    create_config_dirs
    update_progress
    
    # Run health checks
    if [[ "$DRY_RUN" != true ]]; then
        run_health_checks
        update_progress
    fi
    
    # Generate report
    if [[ "$DRY_RUN" != true ]]; then
        generate_report
        update_progress
    fi
    
    echo
    log_success "🎉 Installation completed successfully!"
    echo
    
    if [[ "$DRY_RUN" == true ]]; then
        echo -e "${PURPLE}Dry run completed. No changes were made.${NC}"
        echo -e "Run without ${YELLOW}--dry-run${NC} to perform the actual installation."
    else
        echo -e "${PURPLE}Next steps:${NC}"
        echo -e "1. ${CYAN}Restart your terminal${NC} or run ${YELLOW}source ~/.bashrc${NC}"
        echo -e "2. ${CYAN}Run verification script:${NC} ${YELLOW}./verify.sh${NC}"
        echo -e "3. ${CYAN}Start Docker:${NC} ${YELLOW}sudo systemctl start docker${NC} (Linux) or start Docker Desktop (macOS)"
        echo -e "4. ${CYAN}Configure your tools:${NC} Check the ${YELLOW}configs/${NC} directory"
        echo -e "5. ${CYAN}Explore templates:${NC} Check the ${YELLOW}templates/${NC} directory"
        echo -e "6. ${CYAN}Check installation report:${NC} ${YELLOW}cat ~/.devops-toolkit-install-report-*.txt${NC}"
        echo
        echo -e "${BOLD}${CYAN}📚 Support Documentation Links:${NC}"
        echo -e "${YELLOW}• Git:${NC} https://git-scm.com/doc"
        echo -e "${YELLOW}• Docker:${NC} https://docs.docker.com/"
        echo -e "${YELLOW}• Docker Compose:${NC} https://docs.docker.com/compose/"
        echo -e "${YELLOW}• Kubernetes:${NC} https://kubernetes.io/docs/"
        echo -e "${YELLOW}• Minikube:${NC} https://minikube.sigs.k8s.io/docs/"
        echo -e "${YELLOW}• Terraform:${NC} https://developer.hashicorp.com/terraform/docs"
        echo -e "${YELLOW}• Ansible:${NC} https://docs.ansible.com/"
        echo -e "${YELLOW}• VS Code:${NC} https://code.visualstudio.com/docs"
        echo -e "${YELLOW}• AWS CLI:${NC} https://docs.aws.amazon.com/cli/"
        echo -e "${YELLOW}• Azure CLI:${NC} https://docs.microsoft.com/en-us/cli/azure/"
        echo
        echo -e "${GREEN}Happy DevOps learning! 🚀${NC}"
    fi
    
    # Cleanup temporary files
    cleanup_temp_files
    
    log_to_file "INFO" "Installation completed successfully"
}

# Run main function
main "$@"
