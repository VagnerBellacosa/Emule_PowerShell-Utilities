# Bellacosa Mainframe | Operacao Mula Desvendada
# Windows PowerShell 5.1+ no Windows
Get-NetIPConfiguration | Where-Object IPv4DefaultGateway |
    Select-Object InterfaceAlias,
        @{Name='IPv4Address';Expression={$_.IPv4Address.IPAddress -join ', '}},
        @{Name='IPv4DefaultGateway';Expression={$_.IPv4DefaultGateway.NextHop -join ', '}},
        @{Name='DNS';Expression={$_.DNSServer.ServerAddresses -join ', '}} |
    Format-List
