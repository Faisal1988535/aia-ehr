$ProgressPreference = 'SilentlyContinue'
$sdkPath = "C:\Users\dell\AppData\Local\Android\Sdk"
$cmdlineToolsUrl = "https://dl.google.com/android/repository/commandlinetools-win-11076708_latest.zip"
$zipPath = "$env:TEMP\cmdline-tools.zip"
$extractPath = "$env:TEMP\cmdline-tools-extract"

Write-Host "=== Installing Android SDK Command Line Tools ===" -ForegroundColor Cyan
Write-Host ""

# Download cmdline-tools
Write-Host "Downloading command line tools..."
try {
    Invoke-WebRequest -Uri $cmdlineToolsUrl -OutFile $zipPath -ErrorAction Stop
    Write-Host "Download complete." -ForegroundColor Green
}
catch {
    Write-Error "Failed to download: $_"
    exit 1
}

# Create cmdline-tools directory
$targetDir = "$sdkPath\cmdline-tools"
if (-not (Test-Path $targetDir)) {
    New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
}

# Extract
Write-Host "Extracting..."
try {
    if (Test-Path $extractPath) {
        Remove-Item -Path $extractPath -Recurse -Force
    }
    Expand-Archive -Path $zipPath -DestinationPath $extractPath -Force -ErrorAction Stop
    Write-Host "Extraction complete." -ForegroundColor Green
}
catch {
    Write-Error "Failed to extract: $_"
    exit 1
}

# Move to correct location (cmdline-tools/latest)
$latestDir = "$targetDir\latest"
if (Test-Path $latestDir) {
    Write-Host "Removing old version..."
    Remove-Item -Path $latestDir -Recurse -Force
}

Write-Host "Installing to SDK..."
Move-Item -Path "$extractPath\cmdline-tools" -Destination $latestDir -Force

# Cleanup
Remove-Item $zipPath -Force -ErrorAction SilentlyContinue
Remove-Item $extractPath -Recurse -Force -ErrorAction SilentlyContinue

Write-Host ""
Write-Host "=== Command Line Tools installed successfully! ===" -ForegroundColor Green
Write-Host "Location: $latestDir"
Write-Host ""

# Set ANDROID_HOME if not set
$androidHome = [Environment]::GetEnvironmentVariable('ANDROID_HOME', 'User')
if (-not $androidHome) {
    Write-Host "Setting ANDROID_HOME environment variable..."
    [Environment]::SetEnvironmentVariable('ANDROID_HOME', $sdkPath, 'User')
    Write-Host "ANDROID_HOME set to: $sdkPath" -ForegroundColor Green
}
else {
    Write-Host "ANDROID_HOME already set to: $androidHome"
}

# Add to PATH if needed
$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
$pathsToAdd = @(
    "$sdkPath\cmdline-tools\latest\bin",
    "$sdkPath\platform-tools"
)

foreach ($p in $pathsToAdd) {
    if ($userPath -notlike "*$p*") {
        $userPath = "$userPath;$p"
        Write-Host "Added to PATH: $p" -ForegroundColor Yellow
    }
}

[Environment]::SetEnvironmentVariable('Path', $userPath, 'User')

Write-Host ""
Write-Host "=== Setup Complete! ===" -ForegroundColor Green
Write-Host "Please restart your terminal/VS Code for changes to take effect."
