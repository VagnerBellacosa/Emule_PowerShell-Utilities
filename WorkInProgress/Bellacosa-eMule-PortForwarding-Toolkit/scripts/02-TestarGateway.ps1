[CmdletBinding()]
param([string]$Gateway)
if (-not $Gateway) {
    $gateways = @(Get-NetIPConfiguration | Where-Object { $_.IPv4DefaultGateway } |
        ForEach-Object { $_.IPv4DefaultGateway.NextHop } | Sort-Object -Unique)
} else { $gateways = @($Gateway) }
if (-not $gateways) { throw 'Nenhum gateway IPv4 encontrado.' }
foreach ($g in $gateways) {
    Write-Host "Gateway: $g" -ForegroundColor Cyan
    ping.exe -n 3 $g
    foreach ($port in @(80,443,8080,8443)) {
        Test-NetConnection -ComputerName $g -Port $port -WarningAction SilentlyContinue |
            Select-Object ComputerName, RemotePort, TcpTestSucceeded
    }
}
