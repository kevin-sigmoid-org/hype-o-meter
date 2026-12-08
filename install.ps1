# Windows native local build. Never installs or upgrades compiler packages.
[CmdletBinding()]
param(
  [switch]$Yes,
  [switch]$NoDeps,
  [string]$Prefix = (Join-Path $env:LOCALAPPDATA 'KevinSigmoid\bin'),
  [string]$MsysRoot = 'C:\msys64',
  [string]$CompilerBin = '',
  [switch]$AddToPath
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
function Invoke-Checked([string]$Exe, [string[]]$Arguments) {
  & $Exe @Arguments
  if ($LASTEXITCODE -ne 0) { throw "$Exe failed (exit $LASTEXITCODE)" }
}
# No package-manager calls. In particular, never update an existing MSYS2.
function Find-CompilerPair {
  $dirs = @()
  if ($CompilerBin) {
    $dirs += $CompilerBin
  } else {
    $cmd = Get-Command 'gfortran.exe' -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($null -ne $cmd) { $dirs += (Split-Path -Parent $cmd.Source) }
    $dirs += (Join-Path $MsysRoot 'ucrt64\bin')
    $dirs += (Join-Path $MsysRoot 'mingw64\bin')
  }
  foreach ($dir in $dirs) {
    $fc = Join-Path $dir 'gfortran.exe'
    $cc = Join-Path $dir 'gcc.exe'
    if ((Test-Path -LiteralPath $fc -PathType Leaf) -and (Test-Path -LiteralPath $cc -PathType Leaf)) {
      return [pscustomobject]@{ FC = (Resolve-Path -LiteralPath $fc).Path; CC = (Resolve-Path -LiteralPath $cc).Path }
    }
  }
  throw 'A matching GCC/GFortran pair is required. Install a portable WinLibs toolchain manually (https://winlibs.com/), then run install.ps1 -CompilerBin PATH_TO_MINGW64_BIN. No packages were changed.'
}
$oldPath = $env:Path
Push-Location $PSScriptRoot
try {
  $pair = Find-CompilerPair
  $fc = $pair.FC; $cc = $pair.CC
  $env:Path = "$(Split-Path -Parent $fc);$env:Path"
  New-Item -ItemType Directory -Force -Path 'build' | Out-Null
  Invoke-Checked $cc @('-O2','-std=c99','-Wall','-Wextra','-c','src/platform.c','-o','build/platform.o')
  Invoke-Checked $fc @('-O2','-Wall','-Wextra','-std=f2008','-ffree-line-length-none','-Jbuild','-Ibuild','src/rules.f90','src/main.f90','build/platform.o','-static','-o','build/hype-o-meter.exe')
  Invoke-Checked (Join-Path $PWD 'build\hype-o-meter.exe') @('--version')
  $Prefix = [IO.Path]::GetFullPath($Prefix)
  New-Item -ItemType Directory -Force -Path $Prefix | Out-Null
  $installed = Join-Path $Prefix 'hype-o-meter.exe'
  Copy-Item -LiteralPath 'build/hype-o-meter.exe' -Destination $installed -Force
  Invoke-Checked $installed @('--version')
  $userPath = [Environment]::GetEnvironmentVariable('Path','User')
  if ($AddToPath -and (($userPath -split ';') -notcontains $Prefix)) {
    $newPath = if ([string]::IsNullOrWhiteSpace($userPath)) { $Prefix } else { "$($userPath.TrimEnd(';'));$Prefix" }
    [Environment]::SetEnvironmentVariable('Path',$newPath,'User')
  }
  Write-Host "Kevin is installed: $installed"
  if ($AddToPath) { Write-Host 'Open a new terminal to use hype-o-meter from PATH.' }
  Write-Host "Try: & '$installed' --all --demo"
} finally { $env:Path = $oldPath; Pop-Location }
