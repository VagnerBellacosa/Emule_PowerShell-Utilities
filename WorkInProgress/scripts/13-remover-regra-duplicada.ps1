# Bellacosa Mainframe | Operacao Mula Desvendada
# Windows PowerShell 5.1+ no Windows
[CmdletBinding(SupportsShouldProcess,ConfirmImpact='High')]
param()
# Mantem a regra padronizada criada pelo toolkit.
$Padrao = Get-NetFirewallRule -Name 'Bellacosa-eMule-UDP-61377' -ErrorAction SilentlyContinue
if (-not $Padrao -or $Padrao.Enabled -ne 'True' -or $Padrao.Action -ne 'Allow' -or $Padrao.Direction -ne 'Inbound') {
    throw 'A regra padronizada nao foi encontrada ou nao esta habilitada como Allow/Inbound. Nada removido.'
}
$Antigas = Get-NetFirewallRule -DisplayName 'Bellacosa eMule KAD UDP 61377' -ErrorAction SilentlyContinue
foreach ($Regra in $Antigas) {
    if ($PSCmdlet.ShouldProcess($Regra.DisplayName,'Remover regra inicial duplicada')) {
        Remove-NetFirewallRule -Name $Regra.Name -ErrorAction Stop
    }
}
