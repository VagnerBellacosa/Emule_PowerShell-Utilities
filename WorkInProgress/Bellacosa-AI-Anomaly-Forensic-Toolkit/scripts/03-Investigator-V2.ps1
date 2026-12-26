# BELLACOSA MAINFRAME - CHATGPT ANOMALY INVESTIGATOR V2
Clear-Host
Write-Host "====================================" -ForegroundColor Cyan
Write-Host " BELLACOSA MAINFRAME" -ForegroundColor Yellow
Write-Host " CHATGPT ANOMALY INVESTIGATOR V2" -ForegroundColor Cyan
Write-Host "====================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "PowerShell:" $PSVersionTable.PSVersion
$Texto = $null
Write-Host "AGORA VOLTE AO CHATGPT" -ForegroundColor Yellow
Write-Host "Copie a resposta defeituosa."
Write-Host "Retorne a esta janela."
Read-Host "Pressione ENTER somente depois de copiar" | Out-Null
try {
    $Texto = Get-Clipboard -Raw -ErrorAction Stop
    if ([string]::IsNullOrWhiteSpace($Texto)) {
        Write-Host "ERRO: Clipboard sem texto!" -ForegroundColor Red
        return
    }
    Write-Host "Clipboard carregado!" -ForegroundColor Green
    $Total = $Texto.Length
    $Bytes = [System.Text.Encoding]::UTF8.GetByteCount($Texto)
    $Zeros = [regex]::Matches($Texto, ':0').Count
    $Bind = [regex]::Match($Texto, 'bind:\d+')
    $Percentual = [math]::Round(($Zeros * 2.0 / $Total) * 100, 4)
    Write-Host "RESULTADO DA INVESTIGACAO" -ForegroundColor Cyan
    Write-Host "Caracteres    :" $Total
    Write-Host "Bytes UTF8    :" $Bytes
    Write-Host "Sequencias :0 :" $Zeros
    Write-Host "BIND presente :" $Bind.Success
    Write-Host "BIND valor    :" $Bind.Value
    Write-Host "Percentual :0 :" "$Percentual %"
    Write-Host "PRIMEIROS 150 CARACTERES" -ForegroundColor Yellow
    $Texto.Substring(0, [math]::Min(150, $Total))
    Write-Host "ULTIMOS 150 CARACTERES" -ForegroundColor Yellow
    $Texto.Substring([math]::Max(0, $Total - 150))
    $Pasta = Join-Path $env:USERPROFILE "BellacosaForense"
    New-Item -Path $Pasta -ItemType Directory -Force | Out-Null
    $Data = Get-Date -Format "yyyyMMdd_HHmmss"
    $Arquivo = Join-Path $Pasta "Anomalia_$Data.txt"
    [System.IO.File]::WriteAllText($Arquivo, $Texto, [System.Text.Encoding]::UTF8)
    Write-Host "EVIDENCIA PRESERVADA" -ForegroundColor Green
    Write-Host $Arquivo
    Get-FileHash -Path $Arquivo -Algorithm SHA256 | Format-List
}
catch {
    Write-Host "ERRO DETECTADO" -ForegroundColor Red
    Write-Host $_.Exception.Message
    Write-Host $_.InvocationInfo.PositionMessage
}
