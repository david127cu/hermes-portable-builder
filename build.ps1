# Compila Hermes portable. La carpeta final SIEMPRE debe ser C:\HermesPortable
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$root = 'C:\HermesPortable'
$out  = 'C:\out'
New-Item -ItemType Directory -Force $out, "$root\home", "$root\user\AppData\Local", "$root\user\AppData\Roaming", "$root\tmp" | Out-Null

Invoke-WebRequest https://hermes-agent.nousresearch.com/install.ps1 -OutFile C:\install.ps1 -UseBasicParsing

# Todo lo que el instalador escriba "en el usuario" queda dentro de $root
$env:USERPROFILE  = "$root\user"
$env:LOCALAPPDATA = "$root\user\AppData\Local"
$env:APPDATA      = "$root\user\AppData\Roaming"
$env:HERMES_HOME  = "$root\home"

powershell -NoProfile -ExecutionPolicy Bypass -File C:\install.ps1 -HermesHome "$root\home" -InstallDir "$root\app" -NonInteractive -NoGatewayService
if ($LASTEXITCODE -ne 0) { throw "El instalador fallo ($LASTEXITCODE)" }

$cmd = Get-ChildItem $root -Recurse -File -Include hermes.exe, hermes.cmd |
       Where-Object FullName -notlike '*\cache\*' |
       Where-Object { $_.Directory.Name -in 'bin', 'Scripts' } |
       Sort-Object { $_.FullName -notlike "$root\app\.hermes\bin\*" }, { $_.Directory.Name -ne 'bin' } | Select-Object -First 1
if (-not $cmd) { throw 'No se encontro el lanzador de hermes' }

@"
@echo off
set "USERPROFILE=$root\user"
set "LOCALAPPDATA=$root\user\AppData\Local"
set "APPDATA=$root\user\AppData\Roaming"
set "HERMES_HOME=$root\home"
set "TEMP=$root\tmp"
set "TMP=$root\tmp"
set "PATH=$($cmd.DirectoryName);%PATH%"
call "$($cmd.FullName)" %*
"@ | Set-Content "$root\hermes.bat" -Encoding ascii

@"
model:
  default: qwen
  provider: custom
  base_url: http://192.168.1.19:8081/v1
  context_length: 131072
"@ | Set-Content "$root\home\config.yaml" -Encoding ascii
'HERMES_API_TIMEOUT=1800' | Set-Content "$root\home\.env" -Encoding ascii

& "$root\hermes.bat" --version
if ($LASTEXITCODE -ne 0) { throw 'hermes --version fallo' }

tar.exe -a -c -f "$out\Hermes-portable-win-x64.zip" -C C:\ HermesPortable
if ($LASTEXITCODE -ne 0) { throw 'No se pudo crear el ZIP' }
