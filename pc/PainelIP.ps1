# Liga o painel "entrar por IP" que o Distance (versao 7067) traz escondido na tela Browse.
#   PainelIP.ps1 [-Pasta "...\steamapps\common\Distance"] [-Voltar]
param([string]$Pasta = '', [switch]$Voltar)
$ErrorActionPreference = 'Stop'

function Find-Distance {
    $steam = @()
    foreach ($k in 'HKCU:\Software\Valve\Steam', 'HKLM:\SOFTWARE\WOW6432Node\Valve\Steam') {
        $p = Get-ItemProperty $k -ErrorAction SilentlyContinue
        if ($p.SteamPath) { $steam += $p.SteamPath }
        if ($p.InstallPath) { $steam += $p.InstallPath }
    }
    foreach ($s in $steam) {
        $bibliotecas = @($s)
        $v = Join-Path $s 'steamapps\libraryfolders.vdf'
        if (Test-Path -LiteralPath $v) {
            $bibliotecas += [regex]::Matches([IO.File]::ReadAllText($v), '"path"\s+"([^"]+)"') | ForEach-Object { $_.Groups[1].Value -replace '\\\\', '\' }
        }
        foreach ($b in $bibliotecas) {
            $j = [IO.Path]::Combine($b, 'steamapps\common\Distance')
            if (Test-Path -LiteralPath (Join-Path $j 'Distance_Data\level2')) { return $j }
        }
    }
}

# arquivo, tamanho e pontos: posicao, bytes originais, bytes novos (ligado, altura na tela, camada)
$baixo = [BitConverter]::GetBytes([single]140); $alto = [BitConverter]::GetBytes([single]257)
$atras = [BitConverter]::GetBytes([int]-1);     $frente = [BitConverter]::GetBytes([int]50)
$muda = @(
    @{ Nome = 'level2'; Tam = 1212128; Pontos = @(
        @{ Pos = 175494; Velho = [byte[]]@(0); Novo = [byte[]]@(1) },
        @{ Pos = 319384; Velho = $baixo; Novo = $alto },
        @{ Pos = 1189036; Velho = $atras; Novo = $frente }) },
    @{ Nome = 'resources.assets'; Tam = 1251348756; Pontos = @(
        @{ Pos = 1246364198; Velho = [byte[]]@(0); Novo = [byte[]]@(1) },
        @{ Pos = 1247103792; Velho = $baixo; Novo = $alto },
        @{ Pos = 1249892324; Velho = $atras; Novo = $frente }) }
)

try {
    if (-not $Pasta) {
        if (Get-Process -Name Distance -ErrorAction SilentlyContinue) { throw 'O Distance esta aberto. Feche o jogo e tente de novo.' }
        $Pasta = Find-Distance
        if (-not $Pasta) { throw 'Nao achei o Distance na Steam. Use: PainelIP.ps1 -Pasta "caminho do jogo"' }
    }
    Write-Host "Jogo: $Pasta"
    # confere os dois arquivos inteiros antes de gravar qualquer coisa
    foreach ($m in $muda) {
        $c = [IO.Path]::Combine($Pasta, 'Distance_Data', $m.Nome)
        if ((Get-Item -LiteralPath $c).Length -ne $m.Tam) { throw "$($m.Nome): versao diferente do jogo (esperada: 7067)." }
        $h = [IO.File]::Open($c, 'Open', 'Read', 'ReadWrite')
        try {
            foreach ($p in $m.Pontos) {
                $b = New-Object byte[] $p.Velho.Length
                [void]$h.Seek($p.Pos, 'Begin'); [void]$h.Read($b, 0, $b.Length)
                $t = [BitConverter]::ToString($b)
                if ($t -ne [BitConverter]::ToString($p.Velho) -and $t -ne [BitConverter]::ToString($p.Novo)) { throw "$($m.Nome): conteudo inesperado na posicao $($p.Pos)." }
            }
        } finally { $h.Dispose() }
    }
} catch {
    Write-Host "ERRO: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host 'Nada foi alterado.'
    exit 1
}
try {
    foreach ($m in $muda) {
        $h = [IO.File]::Open([IO.Path]::Combine($Pasta, 'Distance_Data', $m.Nome), 'Open', 'Write', 'None')
        try {
            foreach ($p in $m.Pontos) {
                $b = if ($Voltar) { $p.Velho } else { $p.Novo }
                [void]$h.Seek($p.Pos, 'Begin'); $h.Write([byte[]]$b, 0, $b.Length)
            }
        } finally { $h.Dispose() }
    }
} catch {
    Write-Host "ERRO ao gravar: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host 'Rode de novo, ou use "Verificar integridade dos arquivos" na Steam.'
    exit 1
}
if ($Voltar) { Write-Host 'Pronto: o jogo voltou ao original.' -ForegroundColor Green }
else { Write-Host 'Pronto: abra Multiplayer > Online > Browse e use o painel de IP, embaixo a direita.' -ForegroundColor Green }
