[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidateRange(1,65535)][int]$TcpPort,
    [Parameter(Mandatory)][ValidateRange(1,65535)][int]$UdpPort
)
netstat.exe -ano | Select-String -Pattern ":$TcpPort\s", ":$UdpPort\s"
