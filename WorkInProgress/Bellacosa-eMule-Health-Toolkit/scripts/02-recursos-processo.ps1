# Bellacosa Mainframe | eMule Health Toolkit v1.0
# Windows PowerShell 5.1 | Diagnostico de leitura
param([ValidateRange(1,300)][int]$Intervalo = 2, [ValidateRange(1,100)][int]$Amostras = 5)
$ErrorActionPreference = 'Stop'
$p = Get-Process emule | Select-Object -First 1
$procId = $p.Id
$inicio = $p.StartTime
$cores = [Environment]::ProcessorCount
$prevCpu = $p.CPU
$clock = [System.Diagnostics.Stopwatch]::StartNew()
$prevTime = $clock.Elapsed.TotalSeconds
for ($i=1; $i -le $Amostras; $i++) {
    Start-Sleep -Seconds $Intervalo
    try { $p = Get-Process -Id $procId -ErrorAction Stop } catch { Write-Warning 'Processo encerrou.'; break }
    if ($p.StartTime -ne $inicio) { Write-Warning 'PID reutilizado; medicao encerrada.'; break }
    $now = $clock.Elapsed.TotalSeconds
    $delta = $now - $prevTime
    $cpu = 100 * ($p.CPU - $prevCpu) / ($delta * $cores)
    [pscustomobject]@{
        Hora = Get-Date -Format 'HH:mm:ss'
        PID = $procId
        CPUPercent = [math]::Round([math]::Max(0,$cpu),2)
        RAM_MB = [math]::Round($p.WorkingSet64/1MB,1)
        Privada_MB = [math]::Round($p.PrivateMemorySize64/1MB,1)
        Handles = $p.HandleCount
        Threads = $p.Threads.Count
        Respondendo = $p.Responding
    }
    $prevCpu = $p.CPU
    $prevTime = $now
}
