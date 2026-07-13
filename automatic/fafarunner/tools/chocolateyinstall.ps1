
$ErrorActionPreference = 'Stop'
$url64         = 'https://github.com/fafarunner/fafarunner/releases/download/v3.2.1.396/fafarunner-3.2.1.396-windows-setup-x64.exe'
$urlArm64      = 'https://github.com/fafarunner/fafarunner/releases/download/v3.2.1.396/fafarunner-3.2.1.396-windows-setup-arm64.exe'
$checksum64    = '77887e12543cc508240ea9b0b715b2359c708f162a244556c71f183aef4877de'
$checksumArm64 = '6722988938d2f4af84b8aa5df4488c8634152458bc6c49b1f71ca9651759be75'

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

  softwareName  = 'fafarunner*'

  checksum64    = $selectedChecksum64
  checksumType64= 'sha256'

  silentArgs = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-'
  validExitCodes= @(0, 3010, 1641)
}

Install-ChocolateyPackage @packageArgs
