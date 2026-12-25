# Bellacosa Mainframe | Operacao Mula Desvendada
# Windows PowerShell 5.1+ no Windows
param([ValidateRange(1,3600)][int]$Intervalo = 10)
# Ctrl+C encerra. Contadores globais do Windows, nao exclusivos do eMule.
while ($true) {
    Clear-Host
    Get-Date
    netstat.exe -s -p udp
    Start-Sleep -Seconds $Intervalo
}
