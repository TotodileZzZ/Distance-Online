# Gera a Distance.dll que o servidor precisa, a partir da SUA copia do jogo. So le o jogo.
#   GerarDistanceDll.ps1 -Pasta "...\steamapps\common\Distance"
param([Parameter(Mandatory)][string]$Pasta)
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = 'Tls12'
$dll = Join-Path $Pasta 'Distance_Data\Managed\Assembly-CSharp.dll'
if (-not (Test-Path -LiteralPath $dll)) { throw "Nao achei $dll" }
$t = Join-Path ([IO.Path]::GetTempPath()) ('distance-' + [guid]::NewGuid())
[void](New-Item -ItemType Directory $t)
try {
    $zip = Join-Path $t 'patcher.zip'
    Invoke-WebRequest -UseBasicParsing 'https://github.com/Corecii/Distance-Server/releases/download/package-0.4.0/PatcherWindows.zip' -OutFile $zip
    if ((Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash -ne '6fe5e257fc9e6423bf63dc42bdec6e05863621a480e0c80bf8d709c1ac016024') { throw 'O conversor baixado nao e o esperado.' }
    Expand-Archive -LiteralPath $zip -DestinationPath $t
    '' | & (Join-Path $t 'Patcher\Patcher.exe') $dll
    $saida = Join-Path $PSScriptRoot 'Distance.dll'
    Copy-Item -LiteralPath (Join-Path $t 'Patcher\Distance.dll') -Destination $saida -Force
    Write-Host "Pronto: $saida (copie para o servidor; nao publique, e codigo do jogo)" -ForegroundColor Green
} finally { Remove-Item -LiteralPath $t -Recurse -Force }
