# Bellacosa Mainframe | Operacao Mula Fenix | Windows PowerShell 5.1
param([string]$Temp=(Join-Path $env:USERPROFILE 'Downloads\eMule\Temp'))
Import-Module (Join-Path (Split-Path -Parent $PSScriptRoot) 'RecoveryTools.psm1') -ErrorAction Stop
$Temp=Confirm-Temp $Temp

$rows=@(foreach ($item in (Get-TempInventory $Temp)) {
 $heads=@()
 if ($item.MET) {$heads+=Read-MetHeader ($item.Caminho+'.met')}
 if ($item.BAK) {$heads+=Read-MetHeader ($item.Caminho+'.met.bak')}
 $hashes=@($heads | Where-Object Status -eq 'CABECALHO LEGIVEL' | Select-Object -ExpandProperty Hash -Unique)
 if ($hashes.Count -eq 1) {[pscustomobject]@{Arquivo=$item.Arquivo;Hash=$hashes[0]}}
 elseif ($hashes.Count -gt 1) {Write-Warning "MET e BAK divergem: $($item.Arquivo)"}
})
$rows | Group-Object Hash | Where-Object Count -gt 1 | ForEach-Object {[pscustomobject]@{Hash=$_.Name;Quantidade=$_.Count;Arquivos=$_.Group.Arquivo -join ', '}}
Write-Host 'Coincidencia de hash nao autoriza exclusao; MET e BAK da mesma tarefa contam uma vez.'
