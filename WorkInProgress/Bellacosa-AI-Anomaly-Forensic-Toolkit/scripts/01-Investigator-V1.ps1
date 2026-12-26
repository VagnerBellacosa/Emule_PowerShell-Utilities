# V1 - historico; copiar o texto DEPOIS de abrir o script no ISE.
$Texto = Get-Clipboard -Raw
$Padrao = '(:0){10,}'
$Ocorrencias = [regex]::Matches($Texto, $Padrao)
$Zeros = [regex]::Matches($Texto, ':0').Count
$Bind = [regex]::Matches($Texto, 'bind:\d+')
$Maior = ($Ocorrencias | ForEach-Object {
    $_.Value.Length / 2
} | Measure-Object -Maximum).Maximum
[PSCustomObject]@{
    Caracteres = $Texto.Length
    BytesUTF8 = [Text.Encoding]::UTF8.GetByteCount($Texto)
    TotalZeros = $Zeros
    BlocosRepetidos = $Ocorrencias.Count
    MaiorRepeticao = $Maior
    BindEncontrado = ($Bind.Value -join ', ')
    PercentualAnomalia = [math]::Round((($Zeros * 2) / [math]::Max(1,$Texto.Length)) * 100, 2)
}
$Arquivo = Join-Path ([Environment]::GetFolderPath('Desktop')) ("ChatGPT_Anomalia_{0}.txt" -f (Get-Date -Format 'yyyyMMdd_HHmmss'))
$Texto | Set-Content -Path $Arquivo -Encoding UTF8
Get-FileHash -Path $Arquivo -Algorithm SHA256
