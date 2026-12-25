# Bellacosa Mainframe | Operacao Mula Desvendada
# Windows PowerShell 5.1+ no Windows
[CmdletBinding(SupportsShouldProcess,ConfirmImpact='High')]
param()
# Remove apenas regras do toolkit, incluindo a regra inicial da conversa.
$Regras = @(Get-NetFirewallRule -Name 'Bellacosa-eMule-*' -ErrorAction SilentlyContinue)
$Regras += @(Get-NetFirewallRule -DisplayName 'Bellacosa eMule KAD UDP 61377' -ErrorAction SilentlyContinue)
foreach ($Regra in ($Regras | Sort-Object Name -Unique)) {
    if ($PSCmdlet.ShouldProcess($Regra.DisplayName,'Remover regra')) {
        Remove-NetFirewallRule -Name $Regra.Name -ErrorAction Stop
    }
}
