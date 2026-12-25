# Bellacosa Mainframe | eMule Health Toolkit v1.0
# Windows PowerShell 5.1 | Diagnostico de leitura
param([string]$PreferencesIni)
$p = Get-Process emule -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not $PreferencesIni) {
    $candidates = @(
        (Join-Path $env:LOCALAPPDATA 'eMule\config\preferences.ini'),
        (Join-Path $env:APPDATA 'eMule\config\preferences.ini'),
        (Join-Path $env:ProgramData 'eMule\config\preferences.ini')
    )
    if ($p -and $p.Path) { $candidates += Join-Path (Split-Path -Parent $p.Path) 'config\preferences.ini' }
    $found = @($candidates | Select-Object -Unique | Where-Object { Test-Path -LiteralPath $_ -PathType Leaf })
    if ($found.Count -ne 1) {
        Write-Warning 'Nenhuma ou varias configuracoes localizadas. Informe -PreferencesIni com o caminho correto.'
        $found; return
    }
    $PreferencesIni = $found[0]
}
$item = Get-Item -LiteralPath $PreferencesIni -ErrorAction Stop
Write-Host "Arquivo: $($item.FullName) | Alterado: $($item.LastWriteTime)"
$allowed = @('Port','UDPPort','UDPDisable','MaxConnections','MaxSourcesPerFile','MaxConnectionsPerFiveSeconds','MaxConperFive','MaxUpload','MaxDownload','KadEnabled','NetworkKademlia','NetworkED2K','EnableUPnP','UseUPnP','EnableUPnPPortForwarding')
foreach ($line in (Get-Content -LiteralPath $item.FullName)) {
    if ($line -match '^\s*([^=;#]+?)\s*=\s*(.*?)\s*$') {
        $key=$Matches[1].Trim(); $value=$Matches[2]
        if ($key -in $allowed -and $value -match '^(?:\d+(?:[.,]\d+)?|true|false|yes|no)$') {
            [pscustomobject]@{Chave=$key;Valor=$value}
        }
    }
}
Write-Host 'Campos ausentes podem variar por versao. Configuracao salva pode divergir da sessao ativa. Valores sensiveis omitidos.'
