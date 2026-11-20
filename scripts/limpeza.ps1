<#
.SYNOPSIS
    Remove da TV os apps listados em pacotes-remover.txt, de forma reversível.

.DESCRIPTION
    Usa "pm uninstall --user 0": apps de fábrica voltam com restaurar.ps1.
    Apps de terceiros (como o SmartTube) só voltam reinstalando o APK.
    Com -Simular, só mostra o que seria removido e não altera nada.
    Os removidos são guardados em saidas\removidos-<data>.txt.

.EXAMPLE
    .\scripts\limpeza.ps1 -Ip 192.168.0.50 -Simular
    .\scripts\limpeza.ps1 -Ip 192.168.0.50
#>
param(
    [Parameter(Mandatory = $true)][string]$Ip,
    [int]$Porta = 5555,
    [string]$Lista = "$PSScriptRoot\pacotes-remover.txt",
    [switch]$Simular
)

. "$PSScriptRoot\conexao.ps1"
$alvo = "${Ip}:${Porta}"

$pacotes = Read-ListaPacotes $Lista
if ($pacotes.Count -eq 0) { Write-Error "Nenhum pacote na lista $Lista."; exit 1 }

if (-not (Connect-Tv $alvo)) {
    Write-Error "TV não está pronta. Confira se a depuração está ligada e se o aviso na TV foi aceito."
    exit 1
}

$pastaSaidas = Join-Path (Split-Path $PSScriptRoot -Parent) "saidas"
$arquivoRemovidos = Join-Path $pastaSaidas "removidos-$(Get-Date -Format yyyy-MM-dd).txt"

Write-Output "=== Espaço antes ==="
& adb -s $alvo shell df -h /data

$instalados = @(& adb -s $alvo shell pm list packages --user 0 | ForEach-Object { ($_ -replace '^package:', '').Trim() })

$removidos = 0; $pulados = 0; $falhas = 0; $aRemover = 0
Write-Output "`n=== Pacotes ==="
foreach ($pacote in $pacotes) {
    if ($instalados -notcontains $pacote) {
        Write-Output "[pulado] $pacote (não está instalado)"
        $pulados++
    } elseif ($Simular) {
        Write-Output "[simulação] removeria $pacote"
        $aRemover++
    } else {
        $resposta = ((& adb -s $alvo shell pm uninstall --user 0 $pacote) -join " ").Trim()
        if ($resposta -match 'Success') {
            Write-Output "[removido] $pacote"
            $removidos++
            if (-not (Test-Path $pastaSaidas)) { New-Item -ItemType Directory -Force $pastaSaidas | Out-Null }
            $jaGravados = if (Test-Path $arquivoRemovidos) { Read-ListaPacotes $arquivoRemovidos } else { @() }
            if ($jaGravados -notcontains $pacote) { Add-Content -Path $arquivoRemovidos -Value $pacote -Encoding utf8 }
        } else {
            Write-Output "[falha] ${pacote}: $resposta"
            $falhas++
        }
    }
}

if (-not $Simular) {
    Write-Output "`n=== Espaço depois ==="
    & adb -s $alvo shell df -h /data
}

Write-Output "`n=== Resumo ==="
if ($Simular) {
    Write-Output "Simulação: $aRemover a remover, $pulados pulados. Nada foi alterado."
} else {
    Write-Output "$removidos removidos, $pulados pulados, $falhas com falha."
    if ($removidos -gt 0) { Write-Output "Lista para restaurar: $arquivoRemovidos" }
}
