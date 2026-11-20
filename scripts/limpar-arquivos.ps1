<#
.SYNOPSIS
    Apaga da TV arquivos que só ocupam espaço: APKs temporários do updater da TCL
    e, com -Downloads, os APKs da pasta Download.

.DESCRIPTION
    O updater da TCL (com.tcl.ttvs) baixa atualizações para
    /sdcard/com.tcl.ttvs/download e não apaga os .tmp.apk depois. Ele não pode
    ser removido (cuida da atualização do sistema e da restauração de fábrica),
    então este script faz a limpeza. Pode ser rodado de tempos em tempos.
    Apagar arquivos NÃO dá para desfazer. Com -Simular, só lista.

.EXAMPLE
    .\scripts\limpar-arquivos.ps1 -Ip 192.168.0.50 -Simular
    .\scripts\limpar-arquivos.ps1 -Ip 192.168.0.50 -Downloads
#>
param(
    [Parameter(Mandatory = $true)][string]$Ip,
    [int]$Porta = 5555,
    [switch]$Downloads,
    [switch]$Simular
)

. "$PSScriptRoot\conexao.ps1"
$alvo = "${Ip}:${Porta}"

if (-not (Connect-Tv $alvo)) {
    Write-Error "TV não está pronta. Confira se a depuração está ligada e se o aviso na TV foi aceito."
    exit 1
}

# Cada item: pasta na TV e padrão de nome dos arquivos a apagar.
$alvos = @(@{ Pasta = "/sdcard/com.tcl.ttvs/download"; Nome = "*.tmp.apk" })
if ($Downloads) { $alvos += @{ Pasta = "/sdcard/Download"; Nome = "*.apk" } }

Write-Output "=== Espaço antes ==="
& adb -s $alvo shell df -h /data

$total = 0
foreach ($a in $alvos) {
    $arquivos = @(& adb -s $alvo shell "find $($a.Pasta) -type f -name '$($a.Nome)' 2>/dev/null" | Where-Object { $_.Trim() })
    Write-Output "`n=== $($a.Pasta) ($($arquivos.Count) arquivos) ==="
    foreach ($f in $arquivos) {
        $f = $f.Trim()
        if ($Simular) { Write-Output "[simulação] apagaria $f"; continue }
        & adb -s $alvo shell "rm -f '$f'"
        Write-Output "[apagado] $f"
        $total++
    }
}

if (-not $Simular) {
    Write-Output "`n=== Espaço depois ==="
    & adb -s $alvo shell df -h /data
    Write-Output "`n$total arquivos apagados."
}
