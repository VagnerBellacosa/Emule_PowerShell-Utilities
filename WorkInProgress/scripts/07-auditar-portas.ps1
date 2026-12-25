# Bellacosa Mainframe | Operacao Mula Desvendada
# Windows PowerShell 5.1+ no Windows
Get-NetFirewallRule -DisplayName 'Bellacosa*eMule*' -ErrorAction SilentlyContinue |
    ForEach-Object {
        $regra = $_
        $porta = $regra | Get-NetFirewallPortFilter
        $app = $regra | Get-NetFirewallApplicationFilter
        [pscustomobject]@{
            Regra = $regra.DisplayName
            Protocol = $porta.Protocol
            LocalPort = $porta.LocalPort -join ','
            Program = $app.Program
        }
    } | Format-Table -AutoSize
