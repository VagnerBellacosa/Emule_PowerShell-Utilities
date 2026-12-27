#Requires -RunAsAdministrator
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][ValidateRange(1,65535)][int]$TcpPort,
    [Parameter(Mandatory)][ValidateRange(1,65535)][int]$UdpPort,
    [Parameter(Mandatory)][ValidateScript({Test-Path -LiteralPath $_ -PathType Leaf})][string]$EmuleExe
)
$exe = (Resolve-Path -LiteralPath $EmuleExe).Path
foreach ($item in @(@{Protocol='TCP';Port=$TcpPort},@{Protocol='UDP';Port=$UdpPort})) {
    $name = "Bellacosa-eMule-$($item.Protocol)-$($item.Port)"
    if (Get-NetFirewallRule -Name $name -ErrorAction SilentlyContinue) {
        Write-Warning "Regra $name ja existe. Audite antes de alterar."
        continue
    }
    if ($PSCmdlet.ShouldProcess($name,'Criar regra de entrada privada')) {
        New-NetFirewallRule -Name $name -DisplayName $name -Direction Inbound -Protocol $item.Protocol -LocalPort $item.Port -Program $exe -Action Allow -Profile Private -ErrorAction Stop
    }
}
