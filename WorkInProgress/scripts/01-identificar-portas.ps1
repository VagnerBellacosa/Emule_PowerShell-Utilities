# Bellacosa Mainframe | Operacao Mula Desvendada
# Windows PowerShell 5.1+ no Windows
$Mula = Get-Process emule -ErrorAction Stop | Select-Object -First 1
$Mula | Select-Object Id, ProcessName, Path
Get-NetUDPEndpoint -OwningProcess $Mula.Id -ErrorAction SilentlyContinue |
    Format-Table LocalAddress, LocalPort
Get-NetTCPConnection -OwningProcess $Mula.Id -State Listen -ErrorAction SilentlyContinue |
    Format-Table LocalAddress, LocalPort, State
