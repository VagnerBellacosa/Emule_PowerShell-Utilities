# Revisao do script original: valida DD de entrada antes de processar.
param([string]$Arquivo = "$env:USERPROFILE\Downloads\anomalia.txt")
try {
    if (-not (Test-Path -LiteralPath $Arquivo -PathType Leaf)) {
        throw "Arquivo nao encontrado: $Arquivo. Salve o texto ou passe -Arquivo."
    }
    $Texto = Get-Content -LiteralPath $Arquivo -Raw -Encoding UTF8 -ErrorAction Stop
    if ($null -eq $Texto) { $Texto = '' }
    [PSCustomObject]@{
        Caracteres = $Texto.Length
        Bytes = (Get-Item -LiteralPath $Arquivo -ErrorAction Stop).Length
        Bind = [regex]::Match($Texto, 'bind:\d+').Value
        Repeticoes = [regex]::Matches($Texto, ':0').Count
        SHA256 = (Get-FileHash -LiteralPath $Arquivo -Algorithm SHA256 -ErrorAction Stop).Hash
    } | Format-List
} catch { Write-Error $_.Exception.Message }
