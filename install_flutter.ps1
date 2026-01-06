$ProgressPreference = 'SilentlyContinue'
$url = "https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.38.5-stable.zip"
$zipPath = "flutter_setup.zip"
$destPath = "C:\Users\dell"

Write-Host "Downloading Flutter from $url..."
try {
    Invoke-WebRequest -Uri $url -OutFile $zipPath -ErrorAction Stop
    Write-Host "Download complete."
} catch {
    Write-Error "Failed to download: $_"
    exit 1
}

Write-Host "Extracting Flutter to $destPath..."
try {
    Expand-Archive -Path $zipPath -DestinationPath $destPath -Force -ErrorAction Stop
    Write-Host "Extraction complete."
} catch {
    Write-Error "Failed to extract: $_"
    exit 1
}

Write-Host "Cleaning up zip file..."
Remove-Item $zipPath

Write-Host "Flutter installed successfully to $destPath\flutter"
