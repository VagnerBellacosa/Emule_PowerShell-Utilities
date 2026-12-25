# Bellacosa Mainframe | Operacao Mula Fenix | Windows PowerShell 5.1
param([string]$Temp=(Join-Path $env:USERPROFILE 'Downloads\eMule\Temp'))
Import-Module (Join-Path (Split-Path -Parent $PSScriptRoot) 'RecoveryTools.psm1') -ErrorAction Stop
$Temp=Confirm-Temp $Temp

foreach ($item in (Get-TempInventory $Temp | Where-Object {$_.MET -and $_.BAK})) {
 $m=Read-MetHeader ($item.Caminho+'.met')
 $b=Read-MetHeader ($item.Caminho+'.met.bak')
 [pscustomobject]@{Arquivo=$item.Arquivo;MET=$m.Status;BAK=$b.Status;HashMET=$m.Hash;HashBAK=$b.Hash;HashCoincide=($m.Status -eq 'CABECALHO LEGIVEL' -and $b.Status -eq 'CABECALHO LEGIVEL' -and $m.Hash -eq $b.Hash);BytesMET=(Get-Item -LiteralPath $m.Caminho).Length;BytesBAK=(Get-Item -LiteralPath $b.Caminho).Length}
}
