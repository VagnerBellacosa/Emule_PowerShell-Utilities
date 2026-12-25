# Bellacosa Mainframe | Operacao Mula Desvendada
# Windows PowerShell 5.1+ no Windows
[CmdletBinding(SupportsShouldProcess)]
param(
    [ValidateRange(1,65535)][int[]]$UdpPort = @(61377),
    [ValidateRange(1,65535)][int[]]$TcpPort = @(57423)
)
$ErrorActionPreference = 'Stop'
$Mula = Get-Process emule | Select-Object -First 1
if (-not $Mula.Path) { throw 'Nao foi possivel identificar o executavel.' }
$UDP = @(Get-NetUDPEndpoint -OwningProcess $Mula.Id |
    Select-Object -ExpandProperty LocalPort -Unique)
$TCP = @(Get-NetTCPConnection -OwningProcess $Mula.Id -State Listen -ErrorAction SilentlyContinue |
    Select-Object -ExpandProperty LocalPort -Unique)
Write-Host 'BELLACOSA KAD FIREWALL BOOSTER' -ForegroundColor Cyan
Write-Host "Executavel: $($Mula.Path)"
Write-Host "PID: $($Mula.Id)"
# Valide todas as portas antes de alterar o firewall.
foreach ($Porta in $UdpPort) {
    if ($Porta -notin $UDP) { throw "UDP $Porta nao pertence ao processo." }
}
foreach ($Porta in $TcpPort) {
    if ($Porta -notin $TCP) { throw "TCP $Porta nao esta em Listen no processo." }
}
$Alvos = @(
    foreach ($Porta in ($UdpPort | Select-Object -Unique)) { @{ Protocol='UDP'; Port=$Porta } }
    foreach ($Porta in ($TcpPort | Select-Object -Unique)) { @{ Protocol='TCP'; Port=$Porta } }
)
foreach ($Alvo in $Alvos) {
    $Nome = "Bellacosa-eMule-$($Alvo.Protocol)-$($Alvo.Port)"
    if (Get-NetFirewallRule -Name $Nome -ErrorAction SilentlyContinue) {
        Write-Host "$Nome ja existe; confira com o script 06." -ForegroundColor Yellow
        continue
    }
    if ($PSCmdlet.ShouldProcess($Nome,'Criar regra de entrada')) {
        New-NetFirewallRule -Name $Nome -DisplayName $Nome -Direction Inbound -Protocol $Alvo.Protocol -LocalPort $Alvo.Port -Program $Mula.Path -Action Allow -Profile Private -Enabled True | Out-Null
        Write-Host "$Nome criada" -ForegroundColor Green
    }
}
Write-Host 'Reconecte o Kad e aguarde a verificacao externa.' -ForegroundColor Cyan
