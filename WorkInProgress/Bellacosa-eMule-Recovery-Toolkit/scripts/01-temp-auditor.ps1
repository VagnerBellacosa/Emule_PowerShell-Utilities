# Bellacosa Mainframe | Operacao Mula Fenix | Windows PowerShell 5.1
param([string]$Temp=(Join-Path $env:USERPROFILE 'Downloads\eMule\Temp'))
Import-Module (Join-Path (Split-Path -Parent $PSScriptRoot) 'RecoveryTools.psm1') -ErrorAction Stop
$Temp=Confirm-Temp $Temp

$files=@(Get-ChildItem -LiteralPath $Temp -File)
[pscustomobject]@{Pasta=$Temp;PART=@($files | Where-Object Name -match '\.part$').Count;MET=@($files | Where-Object Name -match '\.part\.met$').Count;BAK=@($files | Where-Object Name -match '\.part\.met\.bak$').Count;TamanhoLogicoGB=[math]::Round(($files|Measure-Object Length -Sum).Sum/1GB,2)} | Format-List
$files | Group-Object Extension | Select-Object Name,Count | Format-Table
