[CmdletBinding()]
param()
Get-NetFirewallRule -DisplayName '*eMule*' -ErrorAction SilentlyContinue | ForEach-Object {
    $rule = $_
    $ports = $rule | Get-NetFirewallPortFilter
    $app = $rule | Get-NetFirewallApplicationFilter
    [pscustomobject]@{
        Name = $rule.Name
        DisplayName = $rule.DisplayName
        Enabled = $rule.Enabled
        Profile = $rule.Profile
        Direction = $rule.Direction
        Action = $rule.Action
        Protocol = $ports.Protocol
        LocalPort = $ports.LocalPort -join ','
        Program = $app.Program
    }
} | Format-Table -AutoSize
