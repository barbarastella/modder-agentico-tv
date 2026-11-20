<#
.SYNOPSIS
    Reinstala na TV os apps de fábrica removidos pela limpeza.ps1.

.DESCRIPTION
    Lê um arquivo saidas\removidos-<data>.txt (um pacote por linha) e roda
    "cmd package install-existing" para cada um. Apps de terceiros (como o
    SmartTube) não voltam assim: precisam do APK.
    Com -Simular, só mostra o que seria restaurado.

.EXAMPLE
    .\scripts\restaurar.ps1 -Ip 192.168.0.50 -Arquivo saidas\removidos-2026-11-20.txt
#>
param(
    [Parameter(Mandatory = $true)][string]$Ip,
    [Parameter(Mandatory = $true)][string]$Arquivo,
    [int]$Porta = 5555,
    [switch]$Simular
)

. "$PSScriptRoot\conexao.ps1"
$alvo = "${Ip}:${Porta}"

$pacotes = Read-ListaPacotes $Arquivo
if ($pacotes.Count -eq 0) { Write-Error "Nenhum pacote em $Arquivo."; exit 1 }

if (-not (Connect-Tv $alvo)) {
    Write-Error "TV não está pronta. Confira se a depuração está ligada e se o aviso na TV foi aceito."
    exit 1
}

$restaurados = 0; $falhas = 0
foreach ($pacote in $pacotes) {
    if ($Simular) {
        Write-Output "[simulação] restauraria $pacote"
        continue
    }
    $resposta = ((& adb -s $alvo shell cmd package install-existing $pacote) -join " ").Trim()
    if ($resposta -match 'installed for user') {
        Write-Output "[restaurado] $pacote"
        $restaurados++
    } else {
        Write-Output "[falha] ${pacote}: $resposta (se for app de terceiros, precisa reinstalar o APK)"
        $falhas++
    }
}

if ($Simular) {
    Write-Output "`nSimulação: $($pacotes.Count) a restaurar. Nada foi alterado."
} else {
    Write-Output "`n$restaurados restaurados, $falhas com falha."
}
