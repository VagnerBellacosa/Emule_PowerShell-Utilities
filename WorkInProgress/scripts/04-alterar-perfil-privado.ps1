# Bellacosa Mainframe | Operacao Mula Desvendada
# Windows PowerShell 5.1+ no Windows
[CmdletBinding(SupportsShouldProcess,ConfirmImpact='High')]
param([Parameter(Mandatory)][string]$InterfaceAlias)
# Use somente em rede residencial de confianca.
$ErrorActionPreference = 'Stop'
Get-NetConnectionProfile -InterfaceAlias $InterfaceAlias
if ($PSCmdlet.ShouldProcess($InterfaceAlias,'Alterar perfil para Private')) {
    Set-NetConnectionProfile -InterfaceAlias $InterfaceAlias -NetworkCategory Private
    Get-NetConnectionProfile -InterfaceAlias $InterfaceAlias
}
