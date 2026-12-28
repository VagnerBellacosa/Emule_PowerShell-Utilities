param([string]$Pasta,[string[]]$KnownMet=@(),[string]$Saida)
$ErrorActionPreference='Stop'
. "$PSScriptRoot\Common.ps1"
if (-not $Pasta) { $Pasta=Get-DefaultTemp }
$files=@(Get-ChildItem -LiteralPath $Pasta -File -Force | Where-Object Name -match '\.part\.met(?:\.bak)?$' | ForEach-Object FullName)
$files=@($files + $KnownMet | Sort-Object -Unique)
$rows=@(foreach ($file in $files) { Read-MetCatalog $file })
$out=Get-OutputFolder $Saida
$rows | Export-Csv -LiteralPath (Join-Path $out 'metadados.csv') -NoTypeInformation -Encoding UTF8
$links=@($rows | Where-Object ED2K | Select-Object -ExpandProperty ED2K -Unique)
[IO.File]::WriteAllLines((Join-Path $out 'links-met.txt'),[string[]]$links,[Text.UTF8Encoding]::new($false))
$rows | Where-Object Erro | Export-Csv -LiteralPath (Join-Path $out 'pendencias-met.csv') -NoTypeInformation -Encoding UTF8
Write-Host ("Catalogos: {0} | Registros: {1} | Links: {2}" -f $files.Count,$rows.Count,$links.Count)
Write-Host "Saida: $out"
