
$ErrorActionPreference = 'Stop'
$url64         = 'https://github.com/picguard/picguard/releases/download/v6.0.1.503/picguard-pro-6.0.1.503-windows-setup-x64.exe'
$urlArm64      = 'https://github.com/picguard/picguard/releases/download/v6.0.1.503/picguard-pro-6.0.1.503-windows-setup-arm64.exe'
$checksum64    = '24b1eb7056074dabad9207e96f08167647099889babfd825920764d4bdfaf882'
$checksumArm64 = 'a1deae1a84a3008523c3e7c18df8455cbdb29f356676004353f9077940ced50d'

# OS/CPU
$osIs64  = [Environment]::Is64BitOperatingSystem
$onArm64 = ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64' -or $env:PROCESSOR_ARCHITEW6432 -eq 'ARM64')

if (($env:ChocolateyForceX86 -eq 'true')) {
    throw "No 32-bit installer is published (force-x86 set)."
} elseif ($onArm64) {
    $selectedUrl64      = $urlArm64
    $selectedChecksum64 = $checksumArm64
} elseif ($osIs64) {
    $selectedUrl64      = $url64
    $selectedChecksum64 = $checksum64
} else {
    throw "No 32-bit installer is published."
}

if (-not $selectedChecksum64 -or ($selectedChecksum64 -notmatch '^[0-9A-Fa-f]{64}$')) {
    throw "Missing or invalid sha256 checksum format for $selectedUrl64"
}

$packageArgs = @{
  packageName   = $env:ChocolateyPackageName
  fileType      = 'exe'
  url64bit      = $selectedUrl64

  softwareName  = 'picguard-pro*'

  checksum64    = $selectedChecksum64
  checksumType64= 'sha256'

  silentArgs = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-'
  validExitCodes= @(0, 3010, 1641)
}

Install-ChocolateyPackage @packageArgs
