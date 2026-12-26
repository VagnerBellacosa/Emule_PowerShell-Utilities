$Texto = Get-Clipboard -Raw
Write-Host "Caracteres:" $Texto.Length
Write-Host "Contem BIND:" ($Texto -match 'bind:\d+')
Write-Host "Versao:" $PSVersionTable.PSVersion
