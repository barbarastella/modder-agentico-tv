<#
.SYNOPSIS
    Funções comuns de conexão com a TV via ADB pela rede.
    Uso: . "$PSScriptRoot\conexao.ps1"
#>

function Connect-Tv([string]$Alvo) {
    if (-not (Get-Command adb -ErrorAction SilentlyContinue)) {
        Write-Warning "adb não encontrado no PATH."
        return $false
    }
    # A primeira tentativa pode dar timeout (TV saindo do modo de espera ou
    # servidor do adb acabando de iniciar), então tenta até 3 vezes.
    $estado = ""
    for ($tentativa = 1; $tentativa -le 3 -and $estado -ne "device"; $tentativa++) {
        & adb connect $Alvo | Out-Null
        $estado = (& adb -s $Alvo get-state) 2>$null
        if ($estado -ne "device" -and $tentativa -lt 3) { Start-Sleep -Seconds 3 }
    }
    return ($estado -eq "device")
}

function Read-ListaPacotes([string]$Caminho) {
    # Um pacote por linha; ignora linhas vazias e comentários com #.
    @(Get-Content -Path $Caminho -Encoding UTF8 |
        ForEach-Object { $_.Trim() } |
        Where-Object { $_ -and -not $_.StartsWith("#") })
}
