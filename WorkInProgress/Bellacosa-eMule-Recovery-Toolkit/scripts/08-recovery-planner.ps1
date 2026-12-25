# Bellacosa Mainframe | Operacao Mula Fenix | Windows PowerShell 5.1
param([string]$Temp=(Join-Path $env:USERPROFILE 'Downloads\eMule\Temp'),[string]$CsvPath)
Import-Module (Join-Path (Split-Path -Parent $PSScriptRoot) 'RecoveryTools.psm1') -ErrorAction Stop
$Temp=Confirm-Temp $Temp

$rows=@(Get-RecoveryPlan $Temp)
$rows | Format-Table Arquivo,Hash,Versao,Status,Detalhe -AutoSize
$rows | Group-Object Status | Select-Object Name,Count | Format-Table
if ($CsvPath) {$rows | Export-Csv -LiteralPath $CsvPath -Delimiter ';' -NoTypeInformation -Encoding UTF8 -NoClobber}
