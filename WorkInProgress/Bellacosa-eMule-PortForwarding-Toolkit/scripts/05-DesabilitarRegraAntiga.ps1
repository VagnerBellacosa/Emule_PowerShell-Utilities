#Requires -RunAsAdministrator
[CmdletBinding(SupportsShouldProcess,ConfirmImpact='High')]
param([Parameter(Mandatory)][string]$RuleName)
if ($RuleName -match '[*?\[\]]') { throw 'Informe o Name exato, sem curingas.' }
$rule = Get-NetFirewallRule -Name $RuleName -ErrorAction Stop
if ($rule.DisplayName -notmatch 'eMule') { throw 'A regra nao parece pertencer ao eMule.' }
if ($PSCmdlet.ShouldProcess($rule.DisplayName,'Desabilitar regra')) {
    Disable-NetFirewallRule -Name $rule.Name -ErrorAction Stop
}
