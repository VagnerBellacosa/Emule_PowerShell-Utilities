# Bellacosa Mainframe | Operacao Mula Fenix | Windows PowerShell 5.1
param([string]$Temp=(Join-Path $env:USERPROFILE 'Downloads\eMule\Temp'),[string]$OutputDir=(Join-Path (Get-Location) ("RecoveryReport-"+(Get-Date -Format "yyyyMMdd-HHmmss"))))
Import-Module (Join-Path (Split-Path -Parent $PSScriptRoot) 'RecoveryTools.psm1') -ErrorAction Stop
$Temp=Confirm-Temp $Temp

if (Test-Path -LiteralPath $OutputDir) {throw 'Pasta de relatorio ja existe.'}
$rows=@(Get-TempInventory $Temp)
$plan=@(Get-RecoveryPlan $Temp)
$groups=@($rows | Group-Object Status | Select-Object Name,Count)
New-Item -ItemType Directory -Path $OutputDir -ErrorAction Stop | Out-Null
$rows | Export-Csv -LiteralPath (Join-Path $OutputDir 'inventario.csv') -Delimiter ';' -NoTypeInformation -Encoding UTF8 -NoClobber
$plan | Export-Csv -LiteralPath (Join-Path $OutputDir 'plano.csv') -Delimiter ';' -NoTypeInformation -Encoding UTF8 -NoClobber
$summary=$groups | ConvertTo-Html -Fragment -PreContent '<h2>Inventario</h2>' | Out-String
$table=$plan | Select-Object Arquivo,Hash,Status,Detalhe | ConvertTo-Html -Fragment -PreContent '<h2>Candidatos</h2>' | Out-String
$head='<style>body{font-family:Arial,sans-serif;margin:2rem;color:#1d2939}table{border-collapse:collapse;width:100%;margin-bottom:2rem}td,th{padding:.55rem;border:1px solid #cbd5e1;text-align:left}th{background:#e2e8f0}h1{color:#234e70}</style><meta charset="utf-8">'
ConvertTo-Html -Title 'Bellacosa - Operacao Mula Fenix' -Head $head -Body @('<h1>Operacao Mula Fenix</h1>','<p>Cabecalho legivel nao comprova integridade. Relatorio privado.</p>',$summary,$table) | Out-File -LiteralPath (Join-Path $OutputDir 'relatorio.html') -Encoding utf8 -NoClobber
Write-Host "Relatorio: $OutputDir"
