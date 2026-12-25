# Bellacosa Mainframe | Operacao Mula Fenix | Windows PowerShell 5.1
param([string]$Temp=(Join-Path $env:USERPROFILE 'Downloads\eMule\Temp'),[string]$CsvPath)
Import-Module (Join-Path (Split-Path -Parent $PSScriptRoot) 'RecoveryTools.psm1') -ErrorAction Stop
$Temp=Confirm-Temp $Temp

$rows=@(Get-TempInventory $Temp)
$rows | Format-Table Arquivo,TamanhoMB,MET,BAK,Status -AutoSize
$rows | Group-Object Status | Select-Object Name,Count | Format-Table
Write-Host 'MET/BAK sem PART:'
Get-ChildItem -LiteralPath $Temp -File | Where-Object Name -match '\.part\.met(\.bak)?$' | Where-Object {
 -not (Test-Path -LiteralPath ($_.FullName -replace '\.met(\.bak)?$','') -PathType Leaf)
} | Select-Object Name
if ($CsvPath) { $rows | Export-Csv -LiteralPath $CsvPath -Delimiter ';' -NoTypeInformation -Encoding UTF8 -NoClobber }
