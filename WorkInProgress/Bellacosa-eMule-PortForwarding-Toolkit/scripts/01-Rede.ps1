# Diagnostico local: IP, gateway, perfil e ARP.
[CmdletBinding()]
param()
ipconfig
Get-NetIPConfiguration | Select-Object InterfaceAlias, IPv4Address, IPv4DefaultGateway
Get-NetConnectionProfile
arp -a
