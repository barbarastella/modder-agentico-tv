<#
.SYNOPSIS
    Diagnóstico somente leitura de uma Android TV via ADB pela rede.

.DESCRIPTION
    Conecta na TV e coleta modelo, arquitetura, RAM, armazenamento, resolução,
    launcher ativo e pacotes instalados. Não altera nada na TV.
    Não imprime número de série nem MAC.

.EXAMPLE
    .\scripts\diagnostico.ps1 -Ip 192.168.0.50
    .\scripts\diagnostico.ps1 -Ip 192.168.0.50 -Saida saidas\diagnostico.txt
#>
param(
    [Parameter(Mandatory = $true)][string]$Ip,
    [int]$Porta = 5555,
    [string]$Saida
)

$alvo = "${Ip}:${Porta}"

function Invoke-TvShell([string]$comando) {
    (& adb -s $alvo shell $comando) -join "`n"
}

function Write-Secao([string]$titulo, [string]$conteudo) {
    $texto = "`n=== $titulo ===`n$conteudo"
    Write-Output $texto
    if ($Saida) { Add-Content -Path $Saida -Value $texto -Encoding utf8 }
}

if (-not (Get-Command adb -ErrorAction SilentlyContinue)) {
    Write-Error "adb não encontrado no PATH."
    exit 1
}

if ($Saida) {
    $pasta = Split-Path $Saida -Parent
    if ($pasta -and -not (Test-Path $pasta)) { New-Item -ItemType Directory -Force $pasta | Out-Null }
    Set-Content -Path $Saida -Value "Diagnóstico gerado em $(Get-Date -Format s)" -Encoding utf8
}

# A primeira tentativa pode dar timeout (TV saindo do modo de espera ou
# servidor do adb acabando de iniciar), então tenta até 3 vezes.
$estado = ""
for ($tentativa = 1; $tentativa -le 3 -and $estado -ne "device"; $tentativa++) {
    & adb connect $alvo | Out-Null
    $estado = (& adb -s $alvo get-state) 2>$null
    if ($estado -ne "device" -and $tentativa -lt 3) { Start-Sleep -Seconds 3 }
}
if ($estado -ne "device") {
    Write-Error "TV não está pronta (estado: '$estado'). Confira se a depuração está ligada e se o aviso na TV foi aceito."
    exit 1
}

Write-Secao "Sistema" (Invoke-TvShell "echo marca=`$(getprop ro.product.brand) modelo=`$(getprop ro.product.model) device=`$(getprop ro.product.device) android=`$(getprop ro.build.version.release) sdk=`$(getprop ro.build.version.sdk)")
Write-Secao "Arquitetura (ABIs)" (Invoke-TvShell "getprop ro.product.cpu.abi; getprop ro.product.cpu.abilist")
Write-Secao "RAM" (Invoke-TvShell "grep -E 'MemTotal|MemAvailable' /proc/meminfo")
Write-Secao "Armazenamento (/data)" (Invoke-TvShell "df -h /data")
Write-Secao "Tela" (Invoke-TvShell "wm size; wm density")
Write-Secao "Launcher ativo (HOME)" (Invoke-TvShell "cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME")
Write-Secao "Candidatos a HOME" (Invoke-TvShell "cmd package query-activities --brief -a android.intent.action.MAIN -c android.intent.category.HOME")

$todos    = @(& adb -s $alvo shell pm list packages)
$sistema  = @(& adb -s $alvo shell pm list packages -s)
$terceiros = @(& adb -s $alvo shell pm list packages -3)
Write-Secao "Contagem de pacotes" "total=$($todos.Count) sistema=$($sistema.Count) terceiros=$($terceiros.Count)"
Write-Secao "Pacotes de terceiros" (($terceiros | Sort-Object) -join "`n")
Write-Secao "Pacotes relevantes (launcher, recomendações, TCL, streaming)" ((
    $todos | Where-Object { $_ -match 'launcher|recommend|tcl|youtube|netflix|amazon|vending' } | Sort-Object
) -join "`n")
