# Bellacosa Mainframe | Operacao Mula Fenix | Windows PowerShell 5.1
param([string]$Temp=(Join-Path $env:USERPROFILE 'Downloads\eMule\Temp'))
Import-Module (Join-Path (Split-Path -Parent $PSScriptRoot) 'RecoveryTools.psm1') -ErrorAction Stop
$Temp=Confirm-Temp $Temp

$rows=@(Get-RecoveryPlan $Temp)
$valid=@($rows|Where-Object Status -eq 'CABECALHO LEGIVEL')
[pscustomobject]@{Candidatos=$rows.Count;CabecalhosLegiveis=$valid.Count;TamanhoLogicoCandidatosGB=[math]::Round(($rows|Measure-Object TamanhoBytes -Sum).Sum/1GB,2);TamanhoLogicoLegiveisGB=[math]::Round(($valid|Measure-Object TamanhoBytes -Sum).Sum/1GB,2)} | Format-List
Write-Host 'Tamanho logico nao mede bytes baixados.'
