[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidateRange(1,65535)][int]$TcpPort,
    [Parameter(Mandatory)][ValidateRange(1,65535)][int]$UdpPort
)
$tcp = @(Get-NetTCPConnection -LocalPort $TcpPort -State Listen -ErrorAction SilentlyContinue)
$udp = @(Get-NetUDPEndpoint -LocalPort $UdpPort -ErrorAction SilentlyContinue)
foreach ($group in @(@{Protocol='TCP';Items=$tcp},@{Protocol='UDP';Items=$udp})) {
    if (-not $group.Items) { Write-Warning "Nenhum socket $($group.Protocol) encontrado."; continue }
    foreach ($socket in $group.Items) {
        $process = Get-Process -Id $socket.OwningProcess -ErrorAction SilentlyContinue
        [pscustomobject]@{Protocol=$group.Protocol;LocalAddress=$socket.LocalAddress;LocalPort=$socket.LocalPort;PID=$socket.OwningProcess;Process=$process.ProcessName}
    }
}
