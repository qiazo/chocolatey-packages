
$ErrorActionPreference = 'Stop'
$url64         = 'https://github.com/picguard/picguard/releases/download/v5.7.2.481/picguard-5.7.2.481-windows-setup-x64.exe'
$urlArm64      = 'https://github.com/picguard/picguard/releases/download/v5.7.2.481/picguard-5.7.2.481-windows-setup-arm64.exe'
$checksum64    = 'ed64b72b8eaf55bab4c27f3e3b388e4749e4b92bb46bbaf9822df3f59dfc7acd'
$checksumArm64 = '9d2ca0af09e4422d50f6df545ca2a23ac24416e10a688fe4003df071a37a7052'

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

  softwareName  = 'picguard*'

  checksum64    = $selectedChecksum64
  checksumType64= 'sha256'

  silentArgs = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-'
  validExitCodes= @(0, 3010, 1641)
}

Install-ChocolateyPackage @packageArgs
