# Bellacosa Mainframe | eMule Health Toolkit v1.0
# Windows PowerShell 5.1 | Diagnostico de leitura
param([switch]$TestarConectividade)
Get-NetIPConfiguration | Where-Object IPv4DefaultGateway |
    Select-Object InterfaceAlias,@{n='IPv4';e={$_.IPv4Address.IPAddress -join ', '}},@{n='Gateway';e={$_.IPv4DefaultGateway.NextHop -join ', '}} | Format-Table
Get-NetAdapter | Where-Object Status -eq Up | Format-Table Name,Status,LinkSpeed
Get-NetAdapterStatistics | Format-Table Name,ReceivedPacketErrors,OutboundPacketErrors,ReceivedDiscardedPackets,OutboundDiscardedPackets
Write-Host 'Contadores UDP globais:'
netstat.exe -s -p udp
Write-Host 'Provedores de seguranca registrados (Windows cliente):'
foreach ($class in @('AntiVirusProduct','FirewallProduct')) {
    try { Get-CimInstance -Namespace root/SecurityCenter2 -ClassName $class -ErrorAction Stop | Select-Object @{n='Categoria';e={$class}},displayName,productState | Format-Table }
    catch { Write-Warning "Inventario $class indisponivel." }
}
if ($TestarConectividade) {
    Write-Host 'Sondas externas opcionais: 1.1.1.1 e api.ipify.org TCP 443.'
    Test-Connection 1.1.1.1 -Count 4 -ErrorAction SilentlyContinue
    Test-NetConnection api.ipify.org -Port 443
}
Write-Host 'LinkSpeed nao e banda contratada. Contadores sao da interface/sistema. TCP 443 nao valida UDP Kad.'
