# Bellacosa Mainframe | Operacao Mula Desvendada
# Windows PowerShell 5.1+ no Windows
[CmdletBinding(SupportsShouldProcess)]
param([ValidateRange(1,65535)][int]$Porta = 61377)
$ErrorActionPreference = 'Stop'
$Mula = Get-Process emule | Select-Object -First 1
if (-not $Mula.Path) { throw 'Nao foi possivel identificar o executavel.' }
if (-not (Get-NetUDPEndpoint -OwningProcess $Mula.Id | Where-Object LocalPort -eq $Porta)) {
    throw 'Porta UDP nao encontrada no processo eMule. Execute o script 01.'
}
$Nome = "Bellacosa-eMule-UDP-$Porta"
if (Get-NetFirewallRule -Name $Nome -ErrorAction SilentlyContinue) {
    Write-Host 'Regra ja existe. Confira com o script 06.'; return
}
if ($PSCmdlet.ShouldProcess($Nome,'Criar regra de entrada')) {
    New-NetFirewallRule -Name $Nome -DisplayName $Nome -Direction Inbound -Protocol UDP -LocalPort $Porta -Program $Mula.Path -Action Allow -Profile Private -Enabled True
}
