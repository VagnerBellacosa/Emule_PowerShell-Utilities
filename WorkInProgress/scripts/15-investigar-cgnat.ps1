# Bellacosa Mainframe | Operacao Mula Desvendada
# Windows PowerShell 5.1+ no Windows
param(
    [string]$InterfaceAlias = 'Ethernet',
    [string]$WanIPv4,
    [switch]$SemConsultaExterna
)
$Config = Get-NetIPConfiguration -InterfaceAlias $InterfaceAlias -ErrorAction Stop
Write-Host 'IP LOCAL:' -ForegroundColor Cyan
$Config.IPv4Address.IPAddress
Write-Host 'GATEWAY:' -ForegroundColor Cyan
$Config.IPv4DefaultGateway.NextHop
$Publico = $null
if (-not $SemConsultaExterna) {
    Write-Host 'IP PUBLICO (ipify):' -ForegroundColor Cyan
    try { $Publico = Invoke-RestMethod 'https://api.ipify.org' -TimeoutSec 15; $Publico }
    catch { Write-Warning 'Nao foi possivel consultar o IP publico.' }
}
Write-Host 'ROTA INTERNET:' -ForegroundColor Cyan
tracert.exe -d -h 8 -w 1000 1.1.1.1
if ($WanIPv4) {
    $ip = $null
    if (-not [System.Net.IPAddress]::TryParse($WanIPv4,[ref]$ip) -or $ip.AddressFamily -ne [System.Net.Sockets.AddressFamily]::InterNetwork) {
        throw 'Informe um IPv4 WAN valido.'
    }
    $b = $ip.GetAddressBytes()
    if ($b[0] -eq 100 -and $b[1] -ge 64 -and $b[1] -le 127) {
        Write-Warning 'WAN na faixa compartilhada 100.64.0.0/10: forte indicio de CGNAT.'
    } elseif ($b[0] -eq 10 -or ($b[0] -eq 172 -and $b[1] -ge 16 -and $b[1] -le 31) -or ($b[0] -eq 192 -and $b[1] -eq 168)) {
        Write-Warning 'WAN privada: NAT adicional ou CGNAT; confirme com a operadora.'
    } elseif ($Publico -and $WanIPv4 -eq $Publico) {
        Write-Host 'WAN coincide com o IP publico; CGNAT IPv4 parece improvavel.'
    } elseif ($Publico) {
        Write-Warning 'WAN diverge do IP publico: investigar NAT adicional, VPN ou outra rota.'
    }
} else {
    Write-Host 'Informe -WanIPv4 com o endereco WAN do roteador para comparar.'
}
Write-Host 'Traceroute sozinho nao confirma nem exclui CGNAT.'
