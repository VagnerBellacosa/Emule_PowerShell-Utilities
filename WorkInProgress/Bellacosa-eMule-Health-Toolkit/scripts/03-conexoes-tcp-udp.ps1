# Bellacosa Mainframe | eMule Health Toolkit v1.0
# Windows PowerShell 5.1 | Diagnostico de leitura
param([switch]$Detalhes)
$p = Get-Process emule -ErrorAction Stop | Select-Object -First 1
$tcp = @(Get-NetTCPConnection -OwningProcess $p.Id -ErrorAction SilentlyContinue)
$udp = @(Get-NetUDPEndpoint -OwningProcess $p.Id -ErrorAction SilentlyContinue)
Write-Host "PID: $($p.Id) | TCP: $($tcp.Count) | UDP endpoints: $($udp.Count)"
$tcp | Group-Object State | Select-Object Name,Count | Format-Table
Write-Host 'TCP em Listen:'
$tcp | Where-Object State -eq Listen | Select-Object LocalAddress,LocalPort,State | Format-Table
Write-Host 'UDP local:'
$udp | Select-Object LocalAddress,LocalPort | Format-Table
if ($Detalhes) {
    Write-Warning 'A listagem inclui IPs remotos; nao publique sem anonimizar.'
    $tcp | Select-Object LocalAddress,LocalPort,RemoteAddress,RemotePort,State | Format-Table
}
Write-Host 'UDP endpoints nao sao sessoes Kad. Listen nao comprova acesso externo.'
