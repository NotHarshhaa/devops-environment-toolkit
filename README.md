# 🚀 DevOps Environment Toolkit for Beginners

<p align="left">
  <img src="./nextjs-app/public/bannertoolkit.png" alt="DevOps Environment Toolkit Banner" width="840">
</p>

> **Enterprise-grade DevOps environment setup with advanced security and reliability features** - Get all essential tools installed, configured, and verified on your local machine with comprehensive error handling, rollback capabilities, and automated health checks!

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Platform](https://img.shields.io/badge/platform-Linux%20%7C%20macOS%20%7C%20Windows-blue)](https://github.com/NotHarshhaa/devops-environment-toolkit-beginners)
[![Version](https://img.shields.io/badge/version-2.0.0-green)](https://github.com/NotHarshhaa/devops-environment-toolkit-beginners)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](http://makeapullrequest.com)

## ✨ What This Toolkit Does

This **enterprise-grade** toolkit automatically installs, configures, and verifies all the essential DevOps tools you need to start your learning journey on your local machine. Version 2.0.0 introduces advanced security features, comprehensive error handling, rollback capabilities, and automated health checks - making it the most reliable and secure DevOps environment setup available for beginners.

### 🛠️ Tools Included

| Category | Tools | Purpose | Features |
|----------|-------|---------|-----------|
| **Version Control** | Git | Code versioning with helpful aliases | Auto-update checking, secure configuration |
| **Containerization** | Docker, Docker Compose | Container management and orchestration | Health monitoring, security scans |
| **Orchestration** | Kubernetes (kubectl + Minikube) | Container orchestration and local development | Version checking, diagnostics |
| **Infrastructure** | Terraform | Infrastructure as Code | Update notifications, validation |
| **Configuration** | Ansible | Configuration management and automation | Security configuration checks |
| **Development** | VS Code | Enhanced development experience with DevOps extensions | Extension verification |
| **Cloud CLI** | AWS CLI, Azure CLI | Multi-cloud management | Credential security checks |

## 🚀 Quick Start

### 🌟 Enhanced Installation Options (v2.0.0)

Choose from multiple installation modes with **enterprise-grade features**:

#### 🔒 Standard Installation (All Tools with Security)
```bash
# Linux/macOS
./install.sh

# Windows PowerShell
.\install.ps1
```
*Features: TLS verification, rollback, update checking, security scans*

#### 🎯 Selective Installation (Choose Your Tools)
```bash
# Linux/macOS - Interactive menu to choose tools
./install.sh --selective

# Windows PowerShell - Interactive menu to choose tools
.\install.ps1 -Selective
```
*Features: Input validation, secure tool selection, progress tracking*

#### 🔍 Preview Installation (See What Would Be Installed)
```bash
# Linux/macOS - Dry run mode
./install.sh --dry-run

# Windows PowerShell - Dry run mode
.\install.ps1 -DryRun
```
*Features: Safe preview, no system changes, detailed logging*

#### 📊 Verbose Installation (Detailed Output)
```bash
# Linux/macOS - Verbose mode with debugging
./install.sh --verbose

# Windows PowerShell - Verbose mode with debugging
.\install.ps1 -Verbose
```
*Features: Detailed logging, step-by-step progress, error diagnostics*

#### 🛡️ Security-First Installation
```bash
# Linux/macOS - Include security configuration checks
./install.sh --security

# Windows PowerShell - Include security configuration checks
.\install.ps1 -Security
```
*Features: Credential scanning, permission checks, security validation*

#### 🌐 Remote Installation
```bash
# Linux/macOS
curl -fsSL https://raw.githubusercontent.com/NotHarshhaa/devops-environment-toolkit-beginners/master/install.sh | bash

# Windows PowerShell
iwr -useb https://raw.githubusercontent.com/NotHarshhaa/devops-environment-toolkit-beginners/master/install.ps1 | iex
```

#### Manual Installation
```bash
git clone https://github.com/NotHarshhaa/devops-environment-toolkit-beginners.git
cd devops-environment-toolkit
chmod +x install.sh
./install.sh
```

## 🎯 Features

### 🚀 Core Features (v2.0.0 Enhanced)
- **🔄 One-Click Local Installation**: Automated setup for all major platforms on your local machine
- **⚡ Lightning Fast**: Optimized installation process - ready in minutes
- **🎨 Pre-configured**: Tools come with sensible defaults and configurations for beginners
- **🔧 Customizable**: Easy to modify and extend as you learn
- **📱 Cross-Platform**: Works on Linux, macOS, and Windows
- **🛡️ Enterprise Security**: TLS verification, credential scanning, permission checks
- **🔄 Advanced Rollback**: Automatic backup and restore functionality on failure
- **📚 Beginner-Friendly**: Clear documentation, examples, and learning resources
- **🎓 Learning-Focused**: Designed specifically for DevOps beginners starting their journey

### 🔒 Security & Reliability Features (NEW)
- **🔐 TLS Certificate Verification**: Secure downloads with certificate validation
- **🛡️ Input Sanitization**: Prevents injection attacks and validates user input
- **🔍 Credential Scanning**: Detects exposed API keys and sensitive data
- **📋 Permission Validation**: Checks and sets appropriate file permissions
- **🔄 Automatic Backup**: Creates backups before making system changes
- **🚨 Rollback on Failure**: Automatic recovery with user confirmation
- **📊 Update Checking**: Notifies when tool updates are available
- **🏥 Health Diagnostics**: Comprehensive system and tool health checks

### ✨ Advanced Installation Features
- **🎯 Selective Installation**: Choose which tools to install with interactive menus
- **📊 Progress Tracking**: Visual progress bars with percentage completion
- **📝 Comprehensive Logging**: Detailed logs saved to files with timestamps
- **✅ System Validation**: Checks disk space, memory, and internet connectivity
- **🔍 Dry Run Mode**: Preview installation without making changes
- **📋 JSON Reports**: Machine-readable reports for automation and CI/CD
- **🎨 Enhanced UI**: Better colors, formatting, and user experience
- **📚 Support Documentation**: Direct links to official documentation for each tool

## 📁 Project Structure (v2.0.0 Enhanced)

```
devops-environment-toolkit/
├── install.sh              # Main installation script (Linux/macOS) - Enhanced v2.0.0
├── install.ps1             # Windows installation script - Enhanced v2.0.0
├── verify.sh               # Tool verification script (Linux/macOS) - Enhanced v2.0.0
├── verify.ps1              # Tool verification script (Windows) - Enhanced v2.0.0
├── scripts/
│   └── setup.sh            # Environment setup script - Enhanced v2.0.0
├── configs/                # Configuration files
│   ├── docker/             # Docker configurations
│   └── vscode/             # VS Code settings
├── templates/              # Project templates
│   └── basic-web-app/      # Simple web application
├── examples/               # Example configurations
└── README.md               # This documentation - Updated for v2.0.0
```

### 📋 Script Capabilities

| Script | Primary Function | Key Features |
|--------|------------------|-------------|
| **install.sh/install.ps1** | Tool Installation | Security scans, rollback, update checking, progress tracking |
| **verify.sh/verify.ps1** | Environment Verification | Health checks, security validation, JSON reports, diagnostics |
| **scripts/setup.sh** | Environment Setup | Backup/restore, validation, customization options |

## 🔧 Post-Installation Setup

After installation, set up your development environment:

### 🛠️ Environment Setup
```bash
# Linux/macOS
./scripts/setup.sh

# Windows PowerShell
.\scripts\setup.sh
```

#### Setup Options:
```bash
# Verbose setup with detailed output
./scripts/setup.sh --verbose

# Preview setup changes
./scripts/setup.sh --dry-run

# Skip backup creation
./scripts/setup.sh --skip-backup

# Skip sample project creation
./scripts/setup.sh --no-sample

# Recover from backup
./scripts/setup.sh --recover
```

### 🔍 Environment Verification
```bash
# Linux/macOS - Standard verification
./verify.sh

# Windows PowerShell - Standard verification
.\verify.ps1

# Enhanced verification with health checks and security scanning
./verify.sh --health --security --verbose

# JSON output for automation
./verify.sh --json
```

### 📊 What You Get After Setup

#### 1. **🔒 Secure Development Environment**
- Validated tool configurations with security checks
- Proper file permissions and access controls
- Credential exposure detection and prevention
- Automated backup and recovery systems

#### 2. **📁 Organized Project Structure**
```
~/.devops-toolkit/
├── configs/           # Tool configurations
├── templates/         # Project templates
├── scripts/          # Utility scripts
├── examples/         # Example configurations
└── system-report.txt # Detailed installation report
```

#### 3. **🚀 Sample Project Ready**
- Complete web application template
- Docker Compose configuration
- VS Code workspace settings
- Git repository with initial commit
- DevOps aliases for productivity

#### 4. **📚 Enhanced Learning Resources**
- Pre-configured development environment
- Comprehensive documentation links
- Health monitoring and diagnostics
- Update notifications for tools

## 🔧 Advanced Customization

The toolkit is designed to be highly customizable and extensible:

### 🎨 Configuration Customization
- **Modify `configs/`**: Change tool configurations and settings
- **Edit `templates/`**: Create custom project templates
- **Extend `scripts/`**: Add utility scripts and automation
- **Update `examples/`**: Add example configurations

### 🔧 Script Customization
- **Installation Scripts**: Add new tools or modify installation logic
- **Verification Scripts**: Extend health checks and validation
- **Setup Script**: Customize environment setup process
- **Add Features**: Implement new security checks or diagnostics

### 📊 Automation Integration
```bash
# JSON output for CI/CD pipelines
./verify.sh --json > verification-results.json

# Automated setup for development environments
./scripts/setup.sh --skip-backup --no-sample

# Security scanning for compliance
./verify.sh --security --verbose > security-report.txt
```

## 🎓 Enhanced Beginner Learning Path (v2.0.0)

With our **enterprise-grade toolkit**, follow this structured learning path with built-in monitoring, security, and best practices:

### 📅 Week-by-Week Learning Journey

#### **Week 1**: Foundation & Security Fundamentals
- **🔒 Security First**: Learn secure development practices
- **📊 Version Control**: Master Git workflows with enhanced aliases
- **🐳 Container Basics**: Learn Docker with health monitoring
- **🛠️ Environment Setup**: Configure your secure development environment
- **📋 Verification**: Use health checks to validate your setup

#### **Week 2**: Infrastructure as Code & Automation
- **🏗️ Terraform**: Learn IaC with update notifications and validation
- **⚙️ Ansible**: Master configuration management with security checks
- **☁️ Cloud Basics**: AWS/Azure CLI with credential security
- **🔄 Automation**: Build your first automated workflows
- **📊 Monitoring**: Track tool versions and system health

#### **Week 3**: Container Orchestration
- **☸️ Kubernetes**: Learn kubectl with diagnostics and health checks
- **🏠 Local Development**: Master Minikube with monitoring
- **🔧 Advanced Docker**: Multi-container applications with Compose
- **🛡️ Security Scanning**: Check for exposed credentials
- **📋 JSON Reporting**: Generate reports for automation

#### **Week 4**: Advanced DevOps Practices
- **🔄 CI/CD Integration**: Use JSON outputs for pipelines
- **🔒 Security Compliance**: Implement security best practices
- **📊 System Monitoring**: Advanced health diagnostics
- **🛠️ Tool Management**: Update checking and version control
- **🚀 Production Readiness**: Prepare for real-world deployment

#### **Week 5-6**: Real-World Projects
- **🏗️ End-to-End Projects**: Complete microservices applications
- **☁️ Cloud Deployment**: Deploy to AWS/Azure with security
- **🔧 Infrastructure Automation**: Terraform + Ansible + Kubernetes
- **📊 Monitoring & Alerting**: System health and security monitoring
- **🔄 Continuous Improvement**: Update management and optimization

### 🎯 Learning Features
- **📊 Progress Tracking**: Built-in verification and health checks
- **🔒 Security Focus**: Learn security best practices from day one
- **🛠️ Hands-On**: Practical projects with real tools
- **📋 Documentation**: Comprehensive guides and examples
- **🔄 Continuous Learning**: Update notifications and version management

> **Enterprise-Ready Learning**: Each week builds upon the previous, taking you from complete beginner to confident DevOps practitioner with **security-first** practices and **enterprise-grade** tooling.

## 📚 Enhanced Documentation & Support

### 📖 Comprehensive Documentation
After installation, you'll have access to **enhanced** support documentation:

#### 📋 Installation Reports
- **Text Report**: `~/.devops-toolkit/system-report.txt`
- **JSON Report**: `~/.devops-toolkit/system-report.json`
- **Setup Log**: `~/.devops-toolkit-setup.log`
- **Verification Log**: `~/.devops-toolkit-verify.log`

#### 🔍 Tool Documentation & Resources
| Tool | Documentation | Version Check | Health Status |
|------|---------------|---------------|---------------|
| **Git** | https://git-scm.com/doc | ✅ Auto-check | ✅ Health monitor |
| **Docker** | https://docs.docker.com/ | ✅ Auto-check | ✅ Daemon status |
| **Kubernetes** | https://kubernetes.io/docs/ | ✅ Auto-check | ✅ Cluster status |
| **Terraform** | https://developer.hashicorp.com/terraform/docs | ✅ Auto-check | ✅ Version validation |
| **Ansible** | https://docs.ansible.com/ | ✅ Auto-check | ✅ Configuration check |
| **VS Code** | https://code.visualstudio.com/docs | ✅ Extension check | ✅ Workspace validation |
| **AWS CLI** | https://docs.aws.amazon.com/cli/ | ✅ Auto-check | ✅ Credential security |
| **Azure CLI** | https://docs.microsoft.com/en-us/cli/azure/ | ✅ Auto-check | ✅ Authentication check |

#### 🛠️ Command Reference
```bash
# Quick verification commands
devops-verify              # Run environment verification
devops-start               # Start sample project
devops-stop                # Stop sample project
devops-logs                # View application logs

# Health and security checks
./verify.sh --health --security
./verify.sh --json --verbose

# Setup and recovery
./scripts/setup.sh --recover
./scripts/setup.sh --verbose
```

#### 🔧 Troubleshooting
- **📊 System Reports**: Detailed environment status
- **🔍 Health Diagnostics**: Tool-specific health checks
- **🛡️ Security Scans**: Credential and permission validation
- **📋 Log Analysis**: Comprehensive logging with timestamps
- **🔄 Recovery Options**: Automatic backup and restore

## 🤝 Contributing to v2.0.0

We welcome contributions to our **enterprise-grade** DevOps toolkit! Please see our [Contributing Guidelines](CONTRIBUTING.md) for details.

### 🚀 Priority Contribution Areas
- **🔒 Security Enhancements**: Add new security checks and validations
- **📊 Monitoring**: Improve health diagnostics and reporting
- **🛠️ Tool Support**: Add support for additional DevOps tools
- **📚 Documentation**: Improve guides and examples
- **🔄 Automation**: Enhance CI/CD integration features

### 💡 Quick Contribution Ideas
- Add support for new tools (Prometheus, Grafana, etc.)
- Improve installation scripts with better error handling
- Create new project templates (microservices, serverless)
- Add more configuration examples and best practices
- Enhance security scanning capabilities
- Improve JSON reporting for automation
- Add container security scanning
- Implement compliance checks

### 🧪 Testing & Validation
- **🔒 Security Testing**: Validate security features and scans
- **📊 Health Monitoring**: Test diagnostics and reporting
- **🔄 Rollback Testing**: Verify backup and recovery functionality
- **🌐 Cross-Platform**: Test on Linux, macOS, and Windows
- **📋 Documentation**: Ensure all features are well-documented

## 📞 Enhanced Support

### 🐛 Bug Reports & Issues
- **🔒 Security Issues**: [Security Advisory](mailto:security@harshhaa.com)
- **🐛 General Bugs**: [GitHub Issues](https://github.com/NotHarshhaa/devops-environment-toolkit-beginners/issues)
- **📊 Feature Requests**: [GitHub Discussions](https://github.com/NotHarshhaa/devops-environment-toolkit-beginners/discussions)
- **📧 Email Support**: [harshhaa@gmail.com](mailto:harshhaa@gmail.com)

### 📋 Support Information
When reporting issues, please include:
- **📊 System Reports**: Attach `~/.devops-toolkit/system-report.txt`
- **📝 Logs**: Include relevant log files (`~/.devops-toolkit-*.log`)
- **🔍 Commands**: Show the exact commands used
- **🌐 Environment**: OS version, tool versions, system specs
- **🛡️ Security**: Any security concerns or findings

### 📚 Self-Service Resources
- **📖 Documentation**: Comprehensive guides and examples
- **🔧 Troubleshooting**: Built-in diagnostics and health checks
- **🔄 Recovery**: Automatic backup and restore functionality
- **📊 Monitoring**: Real-time system and tool health status

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- Inspired by the DevOps community
- Built with ❤️ for beginners
- Special thanks to all contributors

---

## 🚀 Ready to Start Your Secure DevOps Journey? (v2.0.0)

### ⭐ Key Benefits of v2.0.0
- **🔒 Enterprise Security**: TLS verification, credential scanning, permission validation
- **🔄 Advanced Reliability**: Automatic backup, rollback, error recovery
- **📊 Enhanced Monitoring**: Health checks, diagnostics, JSON reporting
- **🛡️ Beginner-Friendly**: Comprehensive validation and guidance
- **🚀 Production Ready**: Enterprise-grade features for learning and production

### 🎯 Installation Options

[![Standard Install](https://img.shields.io/badge/Standard%20Install-FF6B6B?style=for-the-badge&logo=docker&logoColor=white)](https://github.com/NotHarshhaa/devops-environment-toolkit-beginners)
[![Security First](https://img.shields.io/badge/Security%20First-4CAF50?style=for-the-badge&logo=security&logoColor=white)](https://github.com/NotHarshhaa/devops-environment-toolkit-beginners)
[![Advanced Setup](https://img.shields.io/badge/Advanced%20Setup-2196F3?style=for-the-badge&logo=setting&logoColor=white)](https://github.com/NotHarshhaa/devops-environment-toolkit-beginners)

### 📋 Quick Commands
```bash
# Secure installation with verification
curl -fsSL https://raw.githubusercontent.com/NotHarshhaa/devops-environment-toolkit-beginners/master/install.sh | bash && \
./verify.sh --security --health

# Windows PowerShell
iwr -useb https://raw.githubusercontent.com/NotHarshhaa/devops-environment-toolkit-beginners/master/install.ps1 | iex; \
.\verify.ps1 -Security -Health
```

---

**🌟 Perfect for beginners - Star ⭐ this repo if you found it helpful!**

*Built with ❤️ and 🔒 for secure DevOps learning*
