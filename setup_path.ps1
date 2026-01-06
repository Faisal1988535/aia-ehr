$flutterBin = "D:\flutter\bin"
$javaPath = "C:\Program Files\Microsoft\jdk-17.0.17.10-hotspot"

# Update Path
$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
if ($userPath -notlike "*$flutterBin*") {
    $userPath = "$flutterBin;$userPath"
    [Environment]::SetEnvironmentVariable('Path', $userPath, 'User')
    Write-Host "Updated PATH with Flutter: $flutterBin"
}

# Set JAVA_HOME
if (Test-Path $javaPath) {
    [Environment]::SetEnvironmentVariable('JAVA_HOME', $javaPath, 'User')
    Write-Host "Set JAVA_HOME: $javaPath"
}
