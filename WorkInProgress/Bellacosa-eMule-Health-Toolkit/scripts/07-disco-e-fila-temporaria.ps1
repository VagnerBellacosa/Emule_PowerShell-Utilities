# Bellacosa Mainframe | eMule Health Toolkit v1.0
# Windows PowerShell 5.1 | Diagnostico de leitura
param([string]$TempDir, [string]$IncomingDir)
$dirs = @()
if ($TempDir) { $dirs += @{Tipo='Temp';Path=$TempDir} }
if ($IncomingDir) { $dirs += @{Tipo='Incoming';Path=$IncomingDir} }
if (-not $dirs.Count) {
    Write-Host 'Informe -TempDir e/ou -IncomingDir conforme Preferencias > Diretorios.'
}
foreach ($d in $dirs) {
    try {
        $dir = Get-Item -LiteralPath $d.Path -ErrorAction Stop
        if (-not $dir.PSIsContainer) { Write-Warning 'Caminho nao e pasta.'; continue }
        $files = @(Get-ChildItem -LiteralPath $dir.FullName -File -Force -ErrorAction Stop)
        $parts = @($files | Where-Object { $_.Name -match '\.part$' })
        $met = @($files | Where-Object { $_.Name -match '\.part\.met$' })
        $backups = @($files | Where-Object { $_.Name -match '\.part\.met\.bak$' })
        $total = ($files | Measure-Object Length -Sum).Sum
        [pscustomobject]@{
            Tipo=$d.Tipo; Pasta=$dir.FullName; Arquivos=$files.Count
            TotalLogicoGB=[math]::Round($total/1GB,2); Part=$parts.Count
            PartMet=$met.Count; PartMetBak=$backups.Count
            PartMaisAntigo=$(if ($parts.Count) { ($parts | Sort-Object LastWriteTime | Select-Object -First 1).LastWriteTime } else { $null })
        } | Format-List
    } catch { Write-Warning "Pasta indisponivel: $($d.Path) - $($_.Exception.Message)" }
}
Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3' | ForEach-Object {
    $pct = if ($_.Size) { [math]::Round(100*$_.FreeSpace/$_.Size,1) }
    [pscustomobject]@{Unidade=$_.DeviceID;LivreGB=[math]::Round($_.FreeSpace/1GB,2);TotalGB=[math]::Round($_.Size/1GB,2);LivrePercent=$pct}
} | Format-Table
Write-Host 'Contagem direta, sem recursao. Tamanho logico nao equivale a espaco fisico alocado. Arquivo antigo nao prova travamento.'
