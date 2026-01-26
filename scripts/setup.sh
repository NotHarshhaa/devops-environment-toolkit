#!/bin/bash

# DevOps Environment Toolkit - Setup Script
# This script sets up the development environment after installation
# Author: H A R S H H A A
# License: MIT
# Version: 2.0.0

set -euo pipefail

# Global variables
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
LOG_FILE="$HOME/.devops-toolkit-setup.log"
BACKUP_DIR="$HOME/.devops-toolkit-backup"
SETUP_TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
VERBOSE=false
DRY_RUN=false
SKIP_BACKUP=false
CREATE_SAMPLE=true

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
NC='\033[0m' # No Color

# Enhanced logging functions with file output
log_info() {
    local message="$1"
    echo -e "${BLUE}[INFO]${NC} $message"
    log_to_file "INFO" "$message"
}

log_success() {
    local message="$1"
    echo -e "${GREEN}[SUCCESS]${NC} $message"
    log_to_file "SUCCESS" "$message"
}

log_warning() {
    local message="$1"
    echo -e "${YELLOW}[WARNING]${NC} $message"
    log_to_file "WARNING" "$message"
}

log_error() {
    local message="$1"
    echo -e "${RED}[ERROR]${NC} $message"
    log_to_file "ERROR" "$message"
}

log_debug() {
    local message="$1"
    if [[ "$VERBOSE" == true ]]; then
        echo -e "${PURPLE}[DEBUG]${NC} $message"
        log_to_file "DEBUG" "$message"
    fi
}

log_to_file() {
    local level="$1"
    local message="$2"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo "[$timestamp] [$level] $message" >> "$LOG_FILE"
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

# Error handling and recovery
error_handler() {
    local exit_code=$?
    local line_number=$1
    local command="$2"
    
    log_error "Error occurred at line $line_number: $command (exit code: $exit_code)"
    log_to_file "ERROR" "Setup failed at line $line_number: $command (exit code: $exit_code)"
    
    echo
    log_error "Setup failed! Check the log file: $LOG_FILE"
    
    # Offer rollback option
    if [[ "$DRY_RUN" != true ]]; then
        echo
        read -p "Do you want to rollback the setup? (y/N): " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            rollback_setup
        fi
    fi
    
    log_info "You can try to recover by running: $0 --recover"
    exit "$exit_code"
}

trap 'error_handler $LINENO "$BASH_COMMAND"' ERR

# Backup and rollback functionality
backup_existing() {
    if [[ "$SKIP_BACKUP" == true ]]; then
        log_info "Skipping backup as requested"
        return 0
    fi
    
    log_info "Creating backup of existing configurations..."
    
    local backup_path="$BACKUP_DIR/$SETUP_TIMESTAMP"
    mkdir -p "$backup_path"
    
    # Backup existing devops-toolkit directory
    if [[ -d "$HOME/.devops-toolkit" ]]; then
        cp -r "$HOME/.devops-toolkit" "$backup_path/" 2>/dev/null || true
        log_info "Backed up existing ~/.devops-toolkit directory"
    fi
    
    # Backup shell configuration files
    for file in ~/.bashrc ~/.zshrc ~/.profile; do
        if [[ -f "$file" ]]; then
            cp "$file" "$backup_path/" 2>/dev/null || true
        fi
    done
    
    # Backup existing aliases file
    if [[ -f "$HOME/.devops-aliases" ]]; then
        cp "$HOME/.devops-aliases" "$backup_path/" 2>/dev/null || true
    fi
    
    log_success "Backup created at: $backup_path"
    log_to_file "INFO" "Backup created at: $backup_path"
}

rollback_setup() {
    log_info "Rolling back setup..."
    
    local backup_path="$BACKUP_DIR/$SETUP_TIMESTAMP"
    if [[ ! -d "$backup_path" ]]; then
        log_error "No backup found for rollback"
        return 1
    fi
    
    # Restore shell configuration files
    for file in bashrc zshrc profile; do
        if [[ -f "$backup_path/.$file" ]]; then
            cp "$backup_path/.$file" "$HOME/.$file"
            log_info "Restored ~/.bashrc"
        fi
    done
    
    # Restore aliases file
    if [[ -f "$backup_path/.devops-aliases" ]]; then
        cp "$backup_path/.devops-aliases" "$HOME/.devops-aliases"
        log_info "Restored ~/.devops-aliases"
    fi
    
    # Remove created directories and files
    if [[ -d "$HOME/.devops-toolkit" ]]; then
        rm -rf "$HOME/.devops-toolkit"
        log_info "Removed ~/.devops-toolkit directory"
    fi
    
    if [[ -d "$HOME/devops-sample-project" ]]; then
        rm -rf "$HOME/devops-sample-project"
        log_info "Removed sample project directory"
    fi
    
    log_success "Rollback completed"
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
            --skip-backup|-b)
                SKIP_BACKUP=true
                shift
                ;;
            --no-sample|-n)
                CREATE_SAMPLE=false
                shift
                ;;
            --recover|-r)
                recover_setup
                exit 0
                ;;
            --help|-h)
                show_help
                exit 0
                ;;
            --version)
                echo "DevOps Environment Toolkit Setup Script v2.0.0"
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
    echo -e "${BOLD}DevOps Environment Toolkit - Enhanced Setup${NC}"
    echo
    echo -e "${CYAN}Usage:${NC} $0 [OPTIONS]"
    echo
    echo -e "${CYAN}Options:${NC}"
    echo -e "  ${YELLOW}-v, --verbose${NC}           Enable verbose output"
    echo -e "  ${YELLOW}-d, --dry-run${NC}           Show what would be set up without actually doing it"
    echo -e "  ${YELLOW}-b, --skip-backup${NC}      Skip creating backup of existing configurations"
    echo -e "  ${YELLOW}-n, --no-sample${NC}         Skip creating sample project"
    echo -e "  ${YELLOW}-r, --recover${NC}           Restore from backup"
    echo -e "  ${YELLOW}-h, --help${NC}              Show this help message"
    echo -e "  ${YELLOW}--version${NC}               Show version information"
    echo
    echo -e "${CYAN}Examples:${NC}"
    echo -e "  ${YELLOW}$0${NC}                      # Standard setup"
    echo -e "  ${YELLOW}$0 --verbose --dry-run${NC} # Verbose preview of setup"
    echo -e "  ${YELLOW}$0 --skip-backup${NC}        # Setup without backup"
    echo -e "  ${YELLOW}$0 --no-sample${NC}          # Setup without sample project"
    echo -e "  ${YELLOW}$0 --recover${NC}            # Restore from backup"
}

recover_setup() {
    log_info "Looking for latest backup to restore..."
    
    local latest_backup
    latest_backup=$(ls -t "$BACKUP_DIR" 2>/dev/null | head -1)
    
    if [[ -z "$latest_backup" ]]; then
        log_error "No backups found to restore"
        exit 1
    fi
    
    SETUP_TIMESTAMP="$latest_backup"
    rollback_setup
}

# Create necessary directories with enhanced error handling
create_directories() {
    log_info "Creating necessary directories..."
    
    if [[ "$DRY_RUN" == true ]]; then
        log_info "[DRY RUN] Would create directories:"
        log_info "  ~/.devops-toolkit/{configs,templates,scripts,examples}"
        log_info "  ~/.devops-toolkit/configs/{docker,vscode}"
        log_info "  ~/.devops-toolkit/templates/basic-web-app"
        log_info "  ~/.devops-toolkit/scripts"
        log_info "  ~/.devops-toolkit/examples"
        return 0
    fi
    
    local directories=(
        "$HOME/.devops-toolkit"
        "$HOME/.devops-toolkit/configs"
        "$HOME/.devops-toolkit/templates"
        "$HOME/.devops-toolkit/scripts"
        "$HOME/.devops-toolkit/examples"
        "$HOME/.devops-toolkit/configs/docker"
        "$HOME/.devops-toolkit/configs/vscode"
        "$HOME/.devops-toolkit/templates/basic-web-app"
    )
    
    for dir in "${directories[@]}"; do
        if [[ ! -d "$dir" ]]; then
            if ! mkdir -p "$dir"; then
                log_error "Failed to create directory: $dir"
                return 1
            fi
            log_debug "Created directory: $dir"
        else
            log_debug "Directory already exists: $dir"
        fi
    done
    
    # Set appropriate permissions
    chmod 755 "$HOME/.devops-toolkit" 2>/dev/null || true
    
    log_success "Directories created successfully"
}

# Copy configuration files with enhanced validation
copy_configs() {
    log_info "Copying configuration files..."
    
    if [[ "$DRY_RUN" == true ]]; then
        log_info "[DRY RUN] Would copy configuration files from: $PROJECT_ROOT/configs"
        return 0
    fi
    
    # Validate source directory
    if [[ ! -d "$PROJECT_ROOT/configs" ]]; then
        log_warning "Configs directory not found at $PROJECT_ROOT/configs"
        return 0
    fi
    
    # Copy Docker configurations
    if [[ -d "$PROJECT_ROOT/configs/docker" ]]; then
        if ! cp -r "$PROJECT_ROOT/configs/docker"/* ~/.devops-toolkit/configs/docker/ 2>/dev/null; then
            log_warning "Failed to copy some Docker configurations"
        else
            log_debug "Copied Docker configurations"
        fi
    else
        log_warning "Docker configs directory not found at $PROJECT_ROOT/configs/docker"
    fi
    
    # Copy VS Code configurations
    if [[ -d "$PROJECT_ROOT/configs/vscode" ]]; then
        if ! cp -r "$PROJECT_ROOT/configs/vscode"/* ~/.devops-toolkit/configs/vscode/ 2>/dev/null; then
            log_warning "Failed to copy some VS Code configurations"
        else
            log_debug "Copied VS Code configurations"
        fi
    else
        log_warning "VS Code configs directory not found at $PROJECT_ROOT/configs/vscode"
    fi
    
    # Set appropriate permissions
    find ~/.devops-toolkit/configs -type f -exec chmod 644 {} \; 2>/dev/null || true
    
    log_success "Configuration files copied successfully"
}

# Copy templates with enhanced validation
copy_templates() {
    log_info "Copying project templates..."
    
    if [[ "$DRY_RUN" == true ]]; then
        log_info "[DRY RUN] Would copy templates from: $PROJECT_ROOT/templates"
        return 0
    fi
    
    # Validate source directory
    if [[ ! -d "$PROJECT_ROOT/templates" ]]; then
        log_warning "Templates directory not found at $PROJECT_ROOT/templates"
        return 0
    fi
    
    # Copy basic web app template
    if [[ -d "$PROJECT_ROOT/templates/basic-web-app" ]]; then
        if ! cp -r "$PROJECT_ROOT/templates/basic-web-app"/* ~/.devops-toolkit/templates/basic-web-app/ 2>/dev/null; then
            log_warning "Failed to copy some template files"
        else
            log_debug "Copied basic web app template"
        fi
    else
        log_warning "Basic web app template not found at $PROJECT_ROOT/templates/basic-web-app"
    fi
    
    # Set appropriate permissions
    find ~/.devops-toolkit/templates -type f -exec chmod 644 {} \; 2>/dev/null || true
    find ~/.devops-toolkit/templates -type f -name "*.sh" -exec chmod +x {} \; 2>/dev/null || true
    
    log_success "Templates copied successfully"
}

# Copy scripts with enhanced validation
copy_scripts() {
    log_info "Copying utility scripts..."
    
    if [[ "$DRY_RUN" == true ]]; then
        log_info "[DRY RUN] Would copy scripts from: $SCRIPT_DIR"
        return 0
    fi
    
    # Validate source directory
    if [[ ! -d "$SCRIPT_DIR" ]]; then
        log_error "Scripts directory not found at $SCRIPT_DIR"
        return 1
    fi
    
    # Copy script files (excluding setup.sh itself to avoid recursion)
    for script_file in "$SCRIPT_DIR"/*.sh; do
        if [[ -f "$script_file" && "$(basename "$script_file")" != "setup.sh" ]]; then
            if ! cp "$script_file" ~/.devops-toolkit/scripts/ 2>/dev/null; then
                log_warning "Failed to copy script: $(basename "$script_file")"
            else
                log_debug "Copied script: $(basename "$script_file")"
                chmod +x "~/.devops-toolkit/scripts/$(basename "$script_file")" 2>/dev/null || true
            fi
        fi
    done
    
    log_success "Scripts copied successfully"
}

# Set up Git configuration with validation
setup_git() {
    log_info "Setting up Git configuration..."
    
    if [[ "$DRY_RUN" == true ]]; then
        log_info "[DRY RUN] Would set up Git aliases"
        return 0
    fi
    
    # Check if Git is installed
    if ! command -v git >/dev/null 2>&1; then
        log_warning "Git is not installed, skipping Git configuration"
        return 0
    fi
    
    # Set up Git aliases with validation
    local aliases=(
        "st:status"
        "co:checkout"
        "br:branch"
        "ci:commit"
        "unstage:reset HEAD --"
        "last:log -1 HEAD"
        "visual:!gitk"
        "lg:log --color --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit"
    )
    
    for alias_config in "${aliases[@]}"; do
        local alias_name="${alias_config%%:*}"
        local alias_value="${alias_config#*:}"
        
        if ! git config --global "alias.$alias_name" "$alias_value" 2>/dev/null; then
            log_warning "Failed to set Git alias: $alias_name"
        else
            log_debug "Set Git alias: $alias_name"
        fi
    done
    
    log_success "Git configuration updated"
}

# Create sample project with enhanced options
create_sample_project() {
    if [[ "$CREATE_SAMPLE" != true ]]; then
        log_info "Skipping sample project creation as requested"
        return 0
    fi
    
    log_info "Creating sample project..."
    
    local project_dir="$HOME/devops-sample-project"
    
    if [[ "$DRY_RUN" == true ]]; then
        log_info "[DRY RUN] Would create sample project at: $project_dir"
        return 0
    fi
    
    # Check if project already exists
    if [[ -d "$project_dir" ]]; then
        log_warning "Sample project directory already exists: $project_dir"
        read -p "Do you want to remove it and recreate? (y/N): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            log_info "Skipping sample project creation"
            return 0
        fi
        
        if ! rm -rf "$project_dir"; then
            log_error "Failed to remove existing project directory"
            return 1
        fi
    fi
    
    # Create project directory
    if ! mkdir -p "$project_dir"; then
        log_error "Failed to create project directory: $project_dir"
        return 1
    fi
    
    # Copy template if available
    if [[ -d ~/.devops-toolkit/templates/basic-web-app ]]; then
        if ! cp -r ~/.devops-toolkit/templates/basic-web-app/* "$project_dir/"; then
            log_error "Failed to copy template files"
            return 1
        fi
    else
        log_error "Basic web app template not found in ~/.devops-toolkit/templates/basic-web-app"
        return 1
    fi
    
    # Initialize Git repository
    cd "$project_dir" || {
        log_error "Failed to change to project directory"
        return 1
    }
    
    if command -v git >/dev/null 2>&1; then
        if ! git init; then
            log_warning "Failed to initialize Git repository"
        else
            if ! git add .; then
                log_warning "Failed to add files to Git"
            else
                if ! git commit -m "Initial commit: Sample DevOps project"; then
                    log_warning "Failed to create initial Git commit"
                else
                    log_debug "Initialized Git repository with initial commit"
                fi
            fi
        fi
    else
        log_warning "Git not available, skipping repository initialization"
    fi
    
    log_success "Sample project created at: $project_dir"
}

# Set up VS Code workspace
setup_vscode_workspace() {
    log_info "Setting up VS Code workspace..."
    
    local workspace_file="$HOME/devops-sample-project/devops-sample.code-workspace"
    
    cat > "$workspace_file" << 'EOF'
{
  "folders": [
    {
      "name": "DevOps Sample Project",
      "path": "."
    }
  ],
  "settings": {
    "editor.formatOnSave": true,
    "editor.codeActionsOnSave": {
      "source.fixAll": true
    },
    "files.autoSave": "afterDelay",
    "files.autoSaveDelay": 1000
  },
  "extensions": {
    "recommendations": [
      "ms-vscode.vscode-docker",
      "ms-kubernetes-tools.vscode-kubernetes-tools",
      "hashicorp.terraform",
      "redhat.vscode-yaml"
    ]
  }
}
EOF
    
    log_success "VS Code workspace created"
}

# Create useful aliases
create_aliases() {
    log_info "Creating useful aliases..."
    
    local aliases_file="$HOME/.devops-aliases"
    
    cat > "$aliases_file" << 'EOF'
# DevOps Environment Toolkit Aliases

# Docker aliases
alias d='docker'
alias dc='docker-compose'
alias dps='docker ps'
alias dpsa='docker ps -a'
alias di='docker images'
alias drm='docker rm'
alias drmi='docker rmi'
alias dstop='docker stop'
alias dstart='docker start'
alias dlogs='docker logs'
alias dexec='docker exec -it'

# Docker Compose aliases
alias dcup='docker-compose up'
alias dcdown='docker-compose down'
alias dcbuild='docker-compose build'
alias dclogs='docker-compose logs'
alias dcexec='docker-compose exec'

# Git aliases
alias gst='git status'
alias gco='git checkout'
alias gbr='git branch'
alias gci='git commit'
alias gadd='git add'
alias gpush='git push'
alias gpull='git pull'
alias glog='git log --oneline'

# Kubernetes aliases
alias k='kubectl'
alias kgp='kubectl get pods'
alias kgs='kubectl get services'
alias kgd='kubectl get deployments'
alias kd='kubectl describe'
alias kl='kubectl logs'

# Terraform aliases
alias tf='terraform'
alias tfi='terraform init'
alias tfp='terraform plan'
alias tfa='terraform apply'
alias tfd='terraform destroy'

# System aliases
alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'

# DevOps toolkit aliases
alias devops-verify='~/.devops-toolkit/scripts/verify.sh'
alias devops-start='cd ~/devops-sample-project && docker-compose up -d'
alias devops-stop='cd ~/devops-sample-project && docker-compose down'
alias devops-logs='cd ~/devops-sample-project && docker-compose logs -f'
EOF
    
    # Add aliases to bashrc if not already present
    if ! grep -q "devops-aliases" ~/.bashrc; then
        echo "" >> ~/.bashrc
        echo "# Load DevOps aliases" >> ~/.bashrc
        echo "source ~/.devops-aliases" >> ~/.bashrc
    fi
    
    log_success "Aliases created and added to ~/.bashrc"
}

# Enhanced main setup function
main() {
    # Parse command line arguments
    parse_arguments "$@"
    
    # Initialize log file
    mkdir -p "$(dirname "$LOG_FILE")"
    echo "DevOps Environment Toolkit Setup - $(date)" > "$LOG_FILE"
    
    echo -e "${CYAN}Setting up DevOps Environment Toolkit...${NC}"
    echo
    
    log_info "Starting setup with options: VERBOSE=$VERBOSE, DRY_RUN=$DRY_RUN, SKIP_BACKUP=$SKIP_BACKUP, CREATE_SAMPLE=$CREATE_SAMPLE"
    
    # Create backup before making changes
    if [[ "$DRY_RUN" != true ]]; then
        backup_existing
    fi
    
    # Execute setup steps
    create_directories
    copy_configs
    copy_templates
    copy_scripts
    setup_git
    
    if [[ "$CREATE_SAMPLE" == true ]]; then
        create_sample_project
        setup_vscode_workspace
    fi
    
    create_aliases
    
    echo
    log_success "🎉 Setup completed successfully!"
    echo
    echo -e "${PURPLE}Next steps:${NC}"
    echo -e "1. ${CYAN}Reload your shell:${NC} ${YELLOW}source ~/.bashrc${NC}"
    
    if [[ "$CREATE_SAMPLE" == true ]]; then
        echo -e "2. ${CYAN}Navigate to sample project:${NC} ${YELLOW}cd ~/devops-sample-project${NC}"
        echo -e "3. ${CYAN}Start the development environment:${NC} ${YELLOW}devops-start${NC}"
        echo -e "4. ${CYAN}Open VS Code workspace:${NC} ${YELLOW}code devops-sample.code-workspace${NC}"
        echo -e "5. ${CYAN}View logs:${NC} ${YELLOW}devops-logs${NC}"
    fi
    
    echo -e "6. ${CYAN}Verify installation:${NC} ${YELLOW}~/.devops-toolkit/scripts/verify.sh${NC}"
    echo -e "7. ${CYAN}Check setup log:${NC} ${YELLOW}cat $LOG_FILE${NC}"
    echo
    echo -e "${GREEN}Happy DevOps learning! 🚀${NC}"
    
    log_to_file "INFO" "Setup completed successfully"
}

# Run main function with error handling
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi
