# Bellacosa Mainframe | Operacao Mula Desvendada
# Windows PowerShell 5.1+ no Windows
Get-NetFirewallRule -DisplayName 'Bellacosa*eMule*' -ErrorAction SilentlyContinue |
    Format-Table Name, DisplayName, Enabled, Direction, Action, Profile -AutoSize
