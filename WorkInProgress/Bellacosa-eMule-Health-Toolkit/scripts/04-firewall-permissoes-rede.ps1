# Bellacosa Mainframe | eMule Health Toolkit v1.0
# Windows PowerShell 5.1 | Diagnostico de leitura
param([string]$Executavel, [int[]]$UdpPort = @(), [int[]]$TcpPort = @(), [switch]$IncluirGenericas)
$ErrorActionPreference = 'Stop'
$p = Get-Process emule -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not $Executavel -and $p) { $Executavel = $p.Path }
if (-not $Executavel) { throw 'Abra o eMule ou informe -Executavel.' }
if ($p) {
    if (-not $UdpPort.Count) { $UdpPort = @(Get-NetUDPEndpoint -OwningProcess $p.Id -ErrorAction SilentlyContinue | Select-Object -ExpandProperty LocalPort -Unique) }
    if (-not $TcpPort.Count) { $TcpPort = @(Get-NetTCPConnection -OwningProcess $p.Id -State Listen -ErrorAction SilentlyContinue | Select-Object -ExpandProperty LocalPort -Unique) }
}
Get-NetConnectionProfile | Format-Table InterfaceAlias,NetworkCategory
Get-NetFirewallProfile -PolicyStore ActiveStore | Format-Table Name,Enabled,DefaultInboundAction,DefaultOutboundAction
$rules = @(Get-NetFirewallRule -PolicyStore ActiveStore -Enabled True)
foreach ($r in $rules) {
    $app = $r | Get-NetFirewallApplicationFilter
    $program = [Environment]::ExpandEnvironmentVariables([string]$app.Program)
    $specific = $program -eq $Executavel
    if (-not $specific -and (-not $IncluirGenericas -or $program -ne 'Any')) { continue }
    $port = $r | Get-NetFirewallPortFilter
    if (-not $specific) {
        $target = switch ([string]$port.Protocol) {
            'UDP' { $UdpPort }; '17' { $UdpPort }
            'TCP' { $TcpPort }; '6' { $TcpPort }
            'Any' { @($UdpPort)+@($TcpPort) }
            default { @() }
        }
        $match = $false
        foreach ($entry in @($port.LocalPort)) {
            if ($entry -eq 'Any' -and @($target).Count) { $match=$true }
            foreach ($t in @($target)) {
                if ([string]$entry -eq [string]$t) { $match=$true }
                elseif ($entry -match '^(\d+)-(\d+)$') {
                    if ($t -ge [int]$Matches[1] -and $t -le [int]$Matches[2]) { $match=$true }
                }
            }
        }
        if (-not $match) { continue }
    }
    $addr = $r | Get-NetFirewallAddressFilter
    [pscustomobject]@{
        Regra=$r.DisplayName; Acao=$r.Action; Direcao=$r.Direction; Perfil=$r.Profile
        Programa=$app.Program; Protocolo=$port.Protocol
        PortaLocal=$port.LocalPort -join ','
        EnderecoRemoto=$addr.RemoteAddress -join ','
    }
}
Write-Host 'Regras candidatas, nao prova de acesso. Regras de servico, interface, IPsec e filtros adicionais podem alterar o resultado.'
