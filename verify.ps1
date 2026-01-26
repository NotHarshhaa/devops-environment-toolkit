# DevOps Environment Toolkit - Verification Script (Windows PowerShell)
# Author: H A R S H H A A
# License: MIT
# Version: 2.0.0

# Set error action preference
$ErrorActionPreference = "Stop"

# Global variables
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$LogFile = "$env:USERPROFILE\.devops-toolkit-verify.log"
$ReportFile = "$env:USERPROFILE\.devops-toolkit\system-report.txt"
$JsonReportFile = "$env:USERPROFILE\.devops-toolkit\system-report.json"
$Verbose = $false
$JsonOutput = $false
$HealthChecks = $false
$SecurityChecks = $false

# Colors for output
$Colors = @{
    Red = "Red"
    Green = "Green"
    Yellow = "Yellow"
    Blue = "Cyan"
    Purple = "Magenta"
    Cyan = "Cyan"
    White = "White"
}

# ASCII Art Banner
function Show-Banner {
    Write-Host ""
    Write-Host "    ╔══════════════════════════════════════════════════════════════╗" -ForegroundColor $Colors.Cyan
    Write-Host "    ║                                                              ║" -ForegroundColor $Colors.Cyan
    Write-Host "    ║    🔍 DevOps Environment Toolkit - Verification Script 🔍    ║" -ForegroundColor $Colors.Cyan
    Write-Host "    ║                                                              ║" -ForegroundColor $Colors.Cyan
    Write-Host "    ║    Checking your DevOps environment setup...                ║" -ForegroundColor $Colors.Cyan
    Write-Host "    ║                                                              ║" -ForegroundColor $Colors.Cyan
    Write-Host "    ╚══════════════════════════════════════════════════════════════╝" -ForegroundColor $Colors.Cyan
    Write-Host ""
}

# Enhanced logging functions with file logging
function Write-Info {
    param([string]$Message)
    Write-Host "[INFO] $Message" -ForegroundColor $Colors.Blue
    Write-LogFile "INFO" $Message
}

function Write-Success {
    param([string]$Message)
    Write-Host "[✓] $Message" -ForegroundColor $Colors.Green
    Write-LogFile "SUCCESS" $Message
}

function Write-Warning {
    param([string]$Message)
    Write-Host "[!] $Message" -ForegroundColor $Colors.Yellow
    Write-LogFile "WARNING" $Message
}

function Write-Error {
    param([string]$Message)
    Write-Host "[✗] $Message" -ForegroundColor $Colors.Red
    Write-LogFile "ERROR" $Message
}

function Write-Debug {
    param([string]$Message)
    if ($Verbose) {
        Write-Host "[DEBUG] $Message" -ForegroundColor $Colors.Purple
        Write-LogFile "DEBUG" $Message
    }
}

function Write-LogFile {
    param(
        [string]$Level,
        [string]$Message
    )
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    "[$timestamp] [$Level] $Message" | Out-File -FilePath $LogFile -Append -Encoding UTF8
}

# Input validation functions
function Test-ValidInput {
    param(
        [string]$Input,
        [string]$Pattern,
        [string]$Description
    )
    
    if ([string]::IsNullOrWhiteSpace($Input)) {
        Write-Error "Empty input not allowed for $Description"
        return $false
    }
    
    if ($Pattern -and $Input -notmatch $Pattern) {
        Write-Error "Invalid input format for $Description: $Input"
        return $false
    }
    
    # Check for potentially dangerous characters
    if ($Input -match '[;&|`$(){}\[\]]') {
        Write-Error "Potentially dangerous characters detected in $Description"
        return $false
    }
    
    return $true
}

# Enhanced error handling
function Handle-Error {
    param(
        [string]$ErrorMessage,
        [string]$Command
    )
    
    Write-Error "Error occurred: $ErrorMessage"
    Write-LogFile "ERROR" "Verification failed: $ErrorMessage (Command: $Command)"
    
    Write-Host "Verification failed! Check the log file: $LogFile" -ForegroundColor $Red
    exit 1
}

# Version checking with update notifications
function Get-LatestVersion {
    param(
        [string]$ToolName,
        [string]$CurrentVersion,
        [string]$VersionUrl
    )
    
    Write-Debug "Checking for latest version of $ToolName..."
    
    if ([string]::IsNullOrWhiteSpace($VersionUrl)) {
        Write-Debug "No version URL provided for $ToolName"
        return
    }
    
    try {
        $latestVersion = Invoke-RestMethod -Uri $VersionUrl -TimeoutSec 10 -ErrorAction Stop
        if ($latestVersion -is [array]) {
            $latestVersion = $latestVersion[0]
        }
        
        # Clean version string (remove 'v' prefix if present)
        $latestVersion = $latestVersion -replace '^v', ''
        $currentVersion = $CurrentVersion -replace '^v', ''
        
        if ($currentVersion -ne $latestVersion) {
            Write-Warning "$ToolName update available: $currentVersion → $latestVersion"
            Write-LogFile "INFO" "$ToolName update available: $currentVersion → $latestVersion"
        } else {
            Write-Debug "$ToolName is up to date: $currentVersion"
        }
    }
    catch {
        Write-Debug "Could not retrieve latest version for $ToolName`: $($_.Exception.Message)"
    }
}
# Check if command exists and get version with enhanced error handling
function Test-Command {
    param(
        [string]$Command,
        [string]$Name,
        [string]$RequiredVersion = $null
    )
    
    Write-Debug "Checking command: $Command"
    
    try {
        if (Get-Command $Command -ErrorAction SilentlyContinue) {
            $version = Get-CommandVersion -Command $Command
            if ($version -and $version -ne "Unknown") {
                Write-Success "$Name`: $version"
                
                # Check for updates if version URL is available
                switch ($Command) {
                    "git" {
                        Get-LatestVersion -ToolName "Git" -CurrentVersion $version -VersionUrl "https://api.github.com/repos/git/git/releases/latest"
                    }
                    "terraform" {
                        Get-LatestVersion -ToolName "Terraform" -CurrentVersion $version -VersionUrl "https://api.github.com/repos/hashicorp/terraform/releases/latest"
                    }
                    "kubectl" {
                        Get-LatestVersion -ToolName "kubectl" -CurrentVersion $version -VersionUrl "https://storage.googleapis.com/kubernetes-release/release/stable.txt"
                    }
                }
                
                return $true
            } else {
                Write-Success "$Name`: Installed (version unknown)"
                return $true
            }
        } else {
            Write-Error "$Name`: Not installed"
            return $false
        }
    } catch {
        Write-Error "$Name`: Failed to check command status"
        return $false
    }
}

# Get version of a command
# Get version of a command with enhanced error handling
function Get-CommandVersion {
    param([string]$Command)
    
    Write-Debug "Getting version for: $Command"
    
    try {
        switch ($Command) {
            "docker" {
                $version = docker --version 2>$null
                if ($version -match '(\d+\.\d+\.\d+)') {
                    return $Matches[1]
                }
                return "Unknown"
            }
            "docker-compose" {
                $version = docker-compose --version 2>$null
                if ($version -match '(\d+\.\d+\.\d+)') {
                    return $Matches[1]
                }
                return "Unknown"
            }
            "git" {
                $version = git --version 2>$null
                if ($version -match '(\d+\.\d+\.\d+)') {
                    return $Matches[1]
                }
                return "Unknown"
            }
            "terraform" {
                $version = terraform --version 2>$null
                if ($version -match 'Terraform v(\d+\.\d+\.\d+)') {
                    return $Matches[1]
                }
                return "Unknown"
            }
            "ansible" {
                $version = ansible --version 2>$null
                if ($version -match '(\d+\.\d+\.\d+)') {
                    return $Matches[1]
                }
                return "Unknown"
            }
            "kubectl" {
                $version = kubectl version --client 2>$null
                if ($version -match 'GitVersion:"v([\d.]+)') {
                    return $Matches[1]
                }
                # Try alternative format
                if ($version -match '(\d+\.\d+\.\d+)') {
                    return $Matches[1]
                }
                return "Unknown"
            }
            "minikube" {
                $version = minikube version 2>$null
                if ($version -match 'v([\d.]+)') {
                    return $Matches[1]
                }
                return "Unknown"
            }
            "aws" {
                $version = aws --version 2>$null
                if ($version -match 'aws-cli/([\d.]+)') {
                    return $Matches[1]
                }
                return "Unknown"
            }
            "az" {
                $version = az version 2>$null | ConvertFrom-Json -ErrorAction SilentlyContinue
                if ($version.'azure-cli') {
                    return $version.'azure-cli'
                }
                # Fallback to --version
                $version = az --version 2>$null
                if ($version -match '(\d+\.\d+\.\d+)') {
                    return $Matches[1]
                }
                return "Unknown"
            }
            "code" {
                $version = code --version 2>$null
                if ($version) {
                    return $version.Split("`n")[0].Trim()
                }
                return "Unknown"
            }
            default {
                try {
                    $version = & $Command --version 2>$null
                    if ($version -match '(\d+\.\d+\.\d+)') {
                        return $Matches[1]
                    }
                    if ($version) {
                        return $version.Split("`n")[0].Trim()
                    }
                } catch {
                    return "Unknown"
                }
                return "Unknown"
            }
        }
    } catch {
        return "Unknown"
    }
}

# Enhanced Docker daemon status check with health diagnostics
function Test-DockerDaemon {
    Write-Debug "Checking Docker daemon status..."
    
    try {
        if (Get-Command docker -ErrorAction SilentlyContinue) {
            $dockerInfo = docker info 2>$null
            if ($LASTEXITCODE -eq 0) {
                $containersRunning = (docker ps -q 2>$null | Measure-Object).Count
                $imagesCount = (docker images -q 2>$null | Measure-Object).Count
                $dockerVersion = docker --version 2>$null
                if ($dockerVersion -match '(\d+\.\d+\.\d+)') {
                    $dockerVersion = $Matches[1]
                } else {
                    $dockerVersion = "unknown"
                }
                
                Write-Success "Docker daemon: Running (Containers: $containersRunning, Images: $imagesCount, Version: $dockerVersion)"
                
                if ($HealthChecks) {
                    Write-Info "Docker health checks:"
                    
                    # Check disk space for Docker
                    try {
                        $dockerDf = docker system df 2>$null
                        if ($LASTEXITCODE -eq 0) {
                            Write-Info "  Docker disk usage: Available"
                        } else {
                            Write-Warning "  Docker disk usage: Could not determine"
                        }
                    } catch {
                        Write-Warning "  Docker disk usage: Could not determine"
                    }
                    
                    # Check for common issues
                    if ($containersRunning -gt 0) {
                        Write-Info "  Active containers: $containersRunning"
                    } else {
                        Write-Info "  No active containers"
                    }
                    
                    if ($imagesCount -gt 0) {
                        Write-Info "  Available images: $imagesCount"
                    } else {
                        Write-Info "  No images available"
                    }
                }
                
                return $true
            } else {
                Write-Warning "Docker daemon: Not running"
                
                if ($HealthChecks) {
                    Write-Info "Docker diagnostics:"
                    Write-Info "  Start Docker Desktop application"
                    Write-Info "  Check Docker Desktop status in Windows system tray"
                }
                
                return $false
            }
        } else {
            Write-Error "Docker: Not installed"
            return $false
        }
    } catch {
        Write-Warning "Docker daemon: Not running"
        
        if ($HealthChecks) {
            Write-Info "Docker diagnostics:"
            Write-Info "  Start Docker Desktop application"
            Write-Info "  Check Docker Desktop status in Windows system tray"
        }
        
        return $false
    }
}

# Check VS Code extensions
function Test-VSCodeExtensions {
    try {
        if (Get-Command code -ErrorAction SilentlyContinue) {
            Write-Info "Checking VS Code extensions..."
            $extensions = @(
                "ms-vscode.vscode-docker",
                "ms-kubernetes-tools.vscode-kubernetes-tools",
                "hashicorp.terraform",
                "redhat.vscode-yaml",
                "ms-vscode.vscode-json",
                "ms-vscode.powershell"
            )
            
            $installedCount = 0
            $installedExtensions = code --list-extensions 2>$null
            
            foreach ($ext in $extensions) {
                if ($installedExtensions -contains $ext) {
                    $installedCount++
                }
            }
            
            if ($installedCount -eq $extensions.Count) {
                Write-Success "VS Code extensions: All installed ($installedCount/$($extensions.Count))"
            } else {
                Write-Warning "VS Code extensions: $installedCount/$($extensions.Count) installed"
            }
        } else {
            Write-Warning "VS Code: Not installed"
        }
    } catch {
        Write-Warning "VS Code: Not installed"
    }
}

# Check configuration files
function Test-ConfigFiles {
    $configDir = "$env:USERPROFILE\.devops-toolkit"
    
    if (Test-Path $configDir) {
        Write-Success "Configuration directory: $configDir exists"
        
        $subdirs = @("configs", "templates", "scripts", "examples")
        foreach ($dir in $subdirs) {
            $dirPath = Join-Path $configDir $dir
            if (Test-Path $dirPath) {
                Write-Success "  └─ $dir/ directory exists"
            } else {
                Write-Warning "  └─ $dir/ directory missing"
            }
        }
    } else {
        Write-Warning "Configuration directory: $configDir not found"
    }
}

# Check system resources
function Test-SystemResources {
    Write-Info "Checking system resources..."
    
    # Check available memory
    try {
        $memory = Get-WmiObject -Class Win32_OperatingSystem
        $totalMemory = [math]::Round($memory.TotalVisibleMemorySize / 1MB, 2)
        $freeMemory = [math]::Round($memory.FreePhysicalMemory / 1MB, 2)
        $usedMemory = [math]::Round($totalMemory - $freeMemory, 2)
        $memoryPercent = [math]::Round(($usedMemory / $totalMemory) * 100, 1)
        Write-Info "Memory: $usedMemory GB used, $freeMemory GB available of $totalMemory GB total ($memoryPercent% used)"
    } catch {
        Write-Warning "Memory: Unable to determine"
    }
    
    # Check disk space
    try {
        $disk = Get-WmiObject -Class Win32_LogicalDisk -Filter "DeviceID='C:'"
        $totalSpace = [math]::Round($disk.Size / 1GB, 2)
        $freeSpace = [math]::Round($disk.FreeSpace / 1GB, 2)
        $usedSpace = [math]::Round($totalSpace - $freeSpace, 2)
        $diskPercent = [math]::Round(($usedSpace / $totalSpace) * 100, 1)
        Write-Info "Disk space: $usedSpace GB used, $freeSpace GB available of $totalSpace GB total ($diskPercent% used)"
    } catch {
        Write-Warning "Disk space: Unable to determine"
    }
    
    # Check CPU cores
    try {
        $cpu = Get-WmiObject -Class Win32_Processor
        $cpuCores = $cpu.NumberOfCores
        $cpuThreads = $cpu.NumberOfLogicalProcessors
        Write-Info "CPU: $cpuCores cores, $cpuThreads logical processors"
    } catch {
        Write-Warning "CPU: Unable to determine"
    }
    
    # Check Windows version
    try {
        $os = Get-WmiObject -Class Win32_OperatingSystem
        Write-Info "OS: $($os.Caption) (Build: $($os.BuildNumber))"
    } catch {
        Write-Warning "OS: Unable to determine"
    }
}

# Security configuration checks
function Test-SecurityConfig {
    Write-Info "Checking security configurations..."
    
    # Check file permissions on sensitive directories
    $sensitiveDirs = @("$env:USERPROFILE\.ssh", "$env:USERPROFILE\.aws", "$env:USERPROFILE\.azure")
    foreach ($dir in $sensitiveDirs) {
        if (Test-Path $dir) {
            try {
                $acl = Get-Acl $dir
                $accessRules = $acl.Access | Where-Object { $_.IdentityReference -eq "BUILTIN\Users" }
                
                if ($accessRules) {
                    foreach ($rule in $accessRules) {
                        if ($rule.FileSystemRights -match "FullControl|Write|Modify") {
                            Write-Warning "Sensitive directory $dir has permissive access for Users"
                        } else {
                            Write-Success "Sensitive directory $dir has appropriate permissions"
                        }
                    }
                } else {
                    Write-Success "Sensitive directory $dir has restricted permissions"
                }
            } catch {
                Write-Warning "Could not check permissions for $dir`: $($_.Exception.Message)"
            }
        }
    }
    
    # Check for exposed API keys in common locations
    $dangerousPatterns = @("AKIA[0-9A-Z]{16}", "sk-[a-zA-Z0-9]{48}", "ghp_[a-zA-Z0-9]{36}")
    $searchDirs = @("$env:USERPROFILE", "$env:USERPROFILE\.devops-toolkit")
    
    foreach ($pattern in $dangerousPatterns) {
        $found = $false
        foreach ($dir in $searchDirs) {
            if (Test-Path $dir) {
                try {
                    $matches = Select-String -Path $dir -Pattern $pattern -Recurse -ErrorAction SilentlyContinue | Select-Object -First 5
                    if ($matches) {
                        Write-Error "Potential exposed credentials found with pattern: $pattern"
                        $found = $true
                    }
                } catch {
                    # Ignore access denied errors
                }
            }
        }
        if (-not $found) {
            Write-Success "No exposed credentials found for pattern: $pattern"
        }
    }
    
    # Check Windows Defender status
    try {
        $defender = Get-MpComputerStatus -ErrorAction SilentlyContinue
        if ($defender) {
            if ($defender.RealTimeProtectionEnabled) {
                Write-Success "Windows Defender real-time protection: Enabled"
            } else {
                Write-Warning "Windows Defender real-time protection: Disabled"
            }
        }
    } catch {
        Write-Warning "Could not check Windows Defender status"
    }
}

# Generate JSON report
function New-JsonReport {
    Write-Info "Generating JSON system report..."
    
    try {
        $reportData = @{
            timestamp = Get-Date -Format "yyyy-MM-ddTHH:mm:ssZ"
            hostname = $env:COMPUTERNAME
            os = (Get-WmiObject -Class Win32_OperatingSystem).Caption
            version = (Get-WmiObject -Class Win32_OperatingSystem).Version
            architecture = $env:PROCESSOR_ARCHITECTURE
            tools = @{}
            docker_daemon = @{}
            system = @{}
        }
        
        # Add tools information
        $tools = @("docker", "docker-compose", "git", "terraform", "ansible", "kubectl", "minikube", "aws", "az", "code")
        foreach ($tool in $tools) {
            $version = "Not installed"
            if (Get-Command $tool -ErrorAction SilentlyContinue) {
                $version = Get-CommandVersion -Command $tool
            }
            $reportData.tools[$tool] = $version
        }
        
        # Add Docker daemon information
        if (Get-Command docker -ErrorAction SilentlyContinue) {
            $dockerInfo = docker info 2>$null
            if ($LASTEXITCODE -eq 0) {
                $reportData.docker_daemon = @{
                    running = $true
                    containers = (docker ps -q 2>$null | Measure-Object).Count
                    images = (docker images -q 2>$null | Measure-Object).Count
                }
            } else {
                $reportData.docker_daemon = @{
                    running = $false
                    containers = 0
                    images = 0
                }
            }
        } else {
            $reportData.docker_daemon = @{
                running = $false
                containers = 0
                images = 0
            }
        }
        
        # Add system information
        $memory = Get-WmiObject -Class Win32_OperatingSystem
        $disk = Get-WmiObject -Class Win32_LogicalDisk -Filter "DeviceID='C:'"
        $cpu = Get-WmiObject -Class Win32_Processor
        
        $reportData.system = @{
            memory_total = [math]::Round($memory.TotalVisibleMemorySize / 1MB, 2)
            memory_free = [math]::Round($memory.FreePhysicalMemory / 1MB, 2)
            disk_total = [math]::Round($disk.Size / 1GB, 2)
            disk_free = [math]::Round($disk.FreeSpace / 1GB, 2)
            cpu_cores = $cpu.NumberOfCores
            cpu_threads = $cpu.NumberOfLogicalProcessors
        }
        
        # Ensure directory exists
        $reportDir = Split-Path $JsonReportFile -Parent
        if (!(Test-Path $reportDir)) {
            New-Item -ItemType Directory -Path $reportDir -Force | Out-Null
        }
        
        $reportData | ConvertTo-Json -Depth 4 | Out-File -FilePath $JsonReportFile -Encoding UTF8
        Write-Success "JSON report saved to: $JsonReportFile"
    } catch {
        Write-Warning "Failed to generate JSON report: $($_.Exception.Message)"
    }
}
function New-SystemReport {
    $reportFile = "$env:USERPROFILE\.devops-toolkit\system-report.txt"
    
    Write-Info "Generating system report..."
    
    try {
        $reportContent = @"
DevOps Environment Toolkit - System Report
Generated on: $(Get-Date)
==========================================

Operating System:
  Name: $((Get-WmiObject -Class Win32_OperatingSystem).Caption)
  Version: $((Get-WmiObject -Class Win32_OperatingSystem).Version)
  Architecture: $((Get-WmiObject -Class Win32_OperatingSystem).OSArchitecture)

Installed Tools:
"@

        $tools = @("docker", "docker-compose", "git", "terraform", "ansible", "kubectl", "minikube", "aws", "az", "code")
        foreach ($tool in $tools) {
            if (Get-Command $tool -ErrorAction SilentlyContinue) {
                $version = Get-CommandVersion -Command $tool
                $reportContent += "`n  ✓ $tool`: $version"
            } else {
                $reportContent += "`n  ✗ $tool`: Not installed"
            }
        }

        $reportContent += @"

Docker Status:
"@

        if (Get-Command docker -ErrorAction SilentlyContinue) {
            $dockerInfo = docker info 2>$null
            if ($LASTEXITCODE -eq 0) {
                $reportContent += @"
  Status: Running
  Version: $(docker --version)
  Containers: $((docker ps -q 2>$null | Measure-Object).Count) running
  Images: $((docker images -q 2>$null | Measure-Object).Count) available
"@
            } else {
                $reportContent += "`n  Status: Not running"
            }
        } else {
            $reportContent += "`n  Status: Not installed"
        }

        $reportContent += @"

System Resources:
"@

        try {
            $memory = Get-WmiObject -Class Win32_OperatingSystem
            $totalMemory = [math]::Round($memory.TotalVisibleMemorySize / 1MB, 2)
            $freeMemory = [math]::Round($memory.FreePhysicalMemory / 1MB, 2)
            $reportContent += "`n  Total Memory: $totalMemory GB"
            $reportContent += "`n  Free Memory: $freeMemory GB"
        } catch {
            $reportContent += "`n  Memory: Unable to determine"
        }

        try {
            $disk = Get-WmiObject -Class Win32_LogicalDisk -Filter "DeviceID='C:'"
            $totalSpace = [math]::Round($disk.Size / 1GB, 2)
            $freeSpace = [math]::Round($disk.FreeSpace / 1GB, 2)
            $reportContent += "`n  Total Disk Space: $totalSpace GB"
            $reportContent += "`n  Free Disk Space: $freeSpace GB"
        } catch {
            $reportContent += "`n  Disk Space: Unable to determine"
        }

        # Ensure directory exists
        $reportDir = Split-Path $reportFile -Parent
        if (!(Test-Path $reportDir)) {
            New-Item -ItemType Directory -Path $reportDir -Force | Out-Null
        }

        $reportContent | Out-File -FilePath $reportFile -Encoding UTF8
        Write-Success "System report saved to: $reportFile"
    } catch {
        Write-Warning "Failed to generate system report: $($_.Exception.Message)"
    }
}

# Command line argument parsing
function Parse-Arguments {
    param([string[]]$Arguments)
    
    for ($i = 0; $i -lt $Arguments.Length; $i++) {
        switch ($Arguments[$i]) {
            "-Verbose" { 
                $script:Verbose = $true
            }
            "-Json" { 
                $script:JsonOutput = $true
            }
            "-Health" { 
                $script:HealthChecks = $true
            }
            "-Security" { 
                $script:SecurityChecks = $true
            }
            "-Help" { 
                Show-Help
                exit 0
            }
            "-Version" {
                Write-Host "DevOps Environment Toolkit Verification Script v2.0.0"
                exit 0
            }
            default {
                Write-Error "Unknown option: $($Arguments[$i])"
                Show-Help
                exit 1
            }
        }
    }
}

function Show-Help {
    Write-Host "DevOps Environment Toolkit - Enhanced Verification" -ForegroundColor $Colors.White
    Write-Host ""
    Write-Host "Usage: .\verify.ps1 [OPTIONS]" -ForegroundColor $Colors.Cyan
    Write-Host ""
    Write-Host "Options:" -ForegroundColor $Colors.Cyan
    Write-Host "  -Verbose           Enable verbose output" -ForegroundColor $Colors.Yellow
    Write-Host "  -Json              Output results in JSON format" -ForegroundColor $Colors.Yellow
    Write-Host "  -Health            Run detailed health checks" -ForegroundColor $Colors.Yellow
    Write-Host "  -Security          Run security configuration checks" -ForegroundColor $Colors.Yellow
    Write-Host "  -Help              Show this help message" -ForegroundColor $Colors.Yellow
    Write-Host "  -Version           Show version information" -ForegroundColor $Colors.Yellow
    Write-Host ""
    Write-Host "Examples:" -ForegroundColor $Colors.Cyan
    Write-Host "  .\verify.ps1                      # Standard verification" -ForegroundColor $Colors.Yellow
    Write-Host "  .\verify.ps1 -Verbose -Health   # Verbose verification with health checks" -ForegroundColor $Colors.Yellow
    Write-Host "  .\verify.ps1 -Json               # JSON output for automation" -ForegroundColor $Colors.Yellow
    Write-Host "  .\verify.ps1 -Security           # Include security checks" -ForegroundColor $Colors.Yellow
}
# Enhanced main verification function
function Start-Verification {
    # Parse command line arguments
    Parse-Arguments -Arguments $args
    
    # Initialize log file
    $logDir = Split-Path $LogFile -Parent
    if (!(Test-Path $logDir)) {
        New-Item -ItemType Directory -Path $logDir -Force | Out-Null
    }
    "DevOps Environment Toolkit Verification - $(Get-Date)" | Out-File -FilePath $LogFile -Encoding UTF8
    
    Show-Banner
    
    $totalChecks = 0
    $passedChecks = 0
    
    Write-Info "Starting verification of DevOps environment..."
    Write-LogFile "INFO" "Verification started with options: Verbose=$Verbose, JsonOutput=$JsonOutput, HealthChecks=$HealthChecks, SecurityChecks=$SecurityChecks"
    Write-Host ""
    
    # Core tools
    Write-Info "Checking core tools..."
    $coreTools = @("docker", "docker-compose", "git")
    foreach ($tool in $coreTools) {
        $totalChecks++
        if (Test-Command -Command $tool -Name $tool) {
            $passedChecks++
        }
    }
    Write-Host ""
    
    # Infrastructure tools
    Write-Info "Checking infrastructure tools..."
    $infraTools = @("terraform", "ansible", "kubectl", "minikube")
    foreach ($tool in $infraTools) {
        $totalChecks++
        if (Test-Command -Command $tool -Name $tool) {
            $passedChecks++
        }
    }
    Write-Host ""
    
    # Cloud CLIs
    Write-Info "Checking cloud CLIs..."
    $cloudTools = @("aws", "az")
    foreach ($tool in $cloudTools) {
        $totalChecks++
        if (Test-Command -Command $tool -Name $tool) {
            $passedChecks++
        }
    }
    Write-Host ""
    
    # Development tools
    Write-Info "Checking development tools..."
    $devTools = @("code")
    foreach ($tool in $devTools) {
        $totalChecks++
        if (Test-Command -Command $tool -Name $tool) {
            $passedChecks++
        }
    }
    Write-Host ""
    
    # Docker daemon
    Write-Info "Checking Docker daemon..."
    $totalChecks++
    if (Test-DockerDaemon) {
        $passedChecks++
    }
    Write-Host ""
    
    # VS Code extensions
    Test-VSCodeExtensions
    Write-Host ""
    
    # Configuration files
    Test-ConfigFiles
    Write-Host ""
    
    # System resources
    Test-SystemResources
    Write-Host ""
    
    # Security checks
    if ($SecurityChecks) {
        Write-Info "Running security configuration checks..."
        Test-SecurityConfig
        Write-Host ""
    }
    
    # Generate reports
    if ($JsonOutput) {
        New-JsonReport
    } else {
        New-SystemReport
    }
    Write-Host ""
    
    # Summary
    $successRate = [math]::Round(($passedChecks * 100) / $totalChecks)
    
    Write-Host "==========================================" -ForegroundColor $Colors.Purple
    Write-Host "Verification Summary:" -ForegroundColor $Colors.Purple
    Write-Host "  Total checks: $totalChecks"
    Write-Host "  Passed: $passedChecks"
    Write-Host "  Failed: $($totalChecks - $passedChecks)"
    Write-Host "  Success rate: $successRate%"
    Write-Host "==========================================" -ForegroundColor $Colors.Purple
    
    Write-LogFile "INFO" "Verification completed: $passedChecks/$totalChecks checks passed ($successRate%)"
    
    if ($successRate -ge 80) {
        Write-Success "🎉 Your DevOps environment is ready to go!"
    } elseif ($successRate -ge 60) {
        Write-Warning "⚠️  Your environment is mostly ready, but some tools are missing"
    } else {
        Write-Error "❌ Your environment needs more setup. Please run the installation script again."
    }
    
    Write-Host ""
    Write-Host "Next steps:" -ForegroundColor $Colors.Cyan
    if ($JsonOutput) {
        Write-Host "1. Check the JSON report: " -NoNewline
        Write-Host "Get-Content `$JsonReportFile" -ForegroundColor $Colors.Yellow
    } else {
        Write-Host "1. Check the system report: " -NoNewline
        Write-Host "Get-Content `$ReportFile" -ForegroundColor $Colors.Yellow
    }
    Write-Host "2. Start Docker Desktop if not running"
    Write-Host "3. Explore the templates: " -NoNewline
    Write-Host "Get-ChildItem `$env:USERPROFILE\.devops-toolkit\templates" -ForegroundColor $Colors.Yellow
    Write-Host "4. Check out the examples: " -NoNewline
    Write-Host "Get-ChildItem `$env:USERPROFILE\.devops-toolkit\examples" -ForegroundColor $Colors.Yellow
    Write-Host ""
}

# Run main function with error handling
try {
    Start-Verification
} catch {
    Handle-Error -ErrorMessage $_.Exception.Message -Command $_.InvocationInfo.MyCommand.Name
}
