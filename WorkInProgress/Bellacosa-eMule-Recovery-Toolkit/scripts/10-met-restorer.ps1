# Bellacosa Mainframe | Operacao Mula Fenix | Windows PowerShell 5.1
[CmdletBinding(SupportsShouldProcess,ConfirmImpact='High')]
param([string]$Temp=(Join-Path $env:USERPROFILE 'Downloads\eMule\Temp'),[ValidateRange(1,50)][int]$Limite=5,[switch]$Apply,[switch]$BackupConfirmed,[string[]]$PartName=@())
Import-Module (Join-Path (Split-Path -Parent $PSScriptRoot) 'RecoveryTools.psm1') -ErrorAction Stop
$Temp=Confirm-Temp $Temp
if ($Apply -and -not $BackupConfirmed) {throw 'Faca e verifique o backup completo da pasta Temp antes de usar -BackupConfirmed.'}
$plan=@(Get-RecoveryPlan $Temp | Where-Object Status -eq 'CABECALHO LEGIVEL')
if ($PartName.Count) {$plan=@($plan | Where-Object Arquivo -in $PartName)}
$selected=@($plan | Select-Object -First $Limite)
if (-not $selected.Count) {Write-Host 'Nenhum candidato elegivel.'; return}
foreach ($row in $selected) {
 if (-not $Apply) {Write-Host "[SIMULACAO] $($row.Arquivo) | $($row.Hash)" -ForegroundColor Yellow; continue}
 $null=Confirm-Temp $Temp
 if (Test-Path -LiteralPath $row.Destino) {Write-Warning "Destino ja existe: $($row.Arquivo)"; continue}
 $part=$row.Destino -replace '\.met$',''
 if (-not (Test-Path -LiteralPath $part -PathType Leaf)) {Write-Warning "PART ausente: $($row.Arquivo)"; continue}
 $head=Read-MetHeader $row.Origem
 if ($head.Status -ne 'CABECALHO LEGIVEL' -or $head.Hash -ne $row.Hash) {Write-Warning "Backup mudou: $($row.Arquivo)"; continue}
 if ($PSCmdlet.ShouldProcess($row.Destino,"Copiar backup MET para $($row.Hash)")) {
  try {[IO.File]::Copy($row.Origem,$row.Destino,$false); Write-Host "[RESTAURADO] $($row.Arquivo)" -ForegroundColor Green}
  catch {Write-Warning "$($row.Arquivo): $($_.Exception.Message)"}
 }
}
Write-Host 'Abra o eMule apos o lote, verifique status e log, feche antes de continuar.'
