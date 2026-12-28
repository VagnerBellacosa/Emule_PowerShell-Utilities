param([string]$Pasta,[string]$Saida,[switch]$TesteEscrita,[switch]$VerificarVolume)
$ErrorActionPreference='Stop'
. "$PSScriptRoot\Common.ps1"
if (-not $Pasta) { $Pasta=Get-DefaultTemp }
$folder=Get-Item -LiteralPath $Pasta
$folder | Format-List FullName,Attributes,Mode,LinkType,Target
$rows=@(Get-Triples $Pasta)
$rows | Format-Table ID,PART,MET,BAK,FaltaPart -AutoSize
Write-Host ("Grupos: {0} | PART faltante: {1} | MET: {2} | BAK: {3}" -f $rows.Count,@($rows | Where-Object FaltaPart).Count,@($rows | Where-Object MET).Count,@($rows | Where-Object BAK).Count)
icacls "$Pasta"
if ($TesteEscrita) {
    $test=Join-Path $Pasta ('teste-' + [guid]::NewGuid() + '.tmp')
    $f=[IO.File]::Open($test,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
    $f.Dispose()
    Write-Host "Teste OK: $test (arquivo vazio, mantido para auditoria)."
}
if ($VerificarVolume) {
    $drive=[IO.Path]::GetPathRoot($folder.FullName).TrimEnd('\')
    fsutil dirty query $drive
    chkdsk $drive
    Get-PhysicalDisk | Format-Table FriendlyName,MediaType,HealthStatus,OperationalStatus,Size
}
if ($Saida) { $out=Get-OutputFolder $Saida; $rows | Export-Csv -LiteralPath (Join-Path $out 'inventario.csv') -NoTypeInformation -Encoding UTF8 }
