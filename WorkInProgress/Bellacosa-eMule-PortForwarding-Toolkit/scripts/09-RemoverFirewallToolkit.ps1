#Requires -RunAsAdministrator
[CmdletBinding(SupportsShouldProcess,ConfirmImpact='High')]
param(
    [Parameter(Mandatory)][ValidateRange(1,65535)][int]$TcpPort,
    [Parameter(Mandatory)][ValidateRange(1,65535)][int]$UdpPort
)
foreach ($name in @("Bellacosa-eMule-TCP-$TcpPort","Bellacosa-eMule-UDP-$UdpPort")) {
    $rule = Get-NetFirewallRule -Name $name -ErrorAction SilentlyContinue
    if ($rule -and $PSCmdlet.ShouldProcess($name,'Remover regra do toolkit')) {
        Remove-NetFirewallRule -Name $name -ErrorAction Stop
    }
}
