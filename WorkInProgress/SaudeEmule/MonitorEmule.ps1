$Log = Join-Path `
    ([Environment]::GetFolderPath('Desktop')) `
    "eMule_Saude.csv"

while ($true) {

    $p = Get-Process emule `
        -ErrorAction SilentlyContinue

    if ($p) {

        $Registro = [PSCustomObject]@{
            Data       = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
            PID        = $p.Id
            Responding = $p.Responding
            CPU        = $p.CPU
            Handles    = $p.Handles
            Threads    = $p.Threads.Count
            RAM_MB     = [math]::Round(
                $p.WorkingSet64 / 1MB, 2
            )
            Private_MB = [math]::Round(
                $p.PrivateMemorySize64 / 1MB, 2
            )
            Status     = "ONLINE"
        }

    } else {

        $Registro = [PSCustomObject]@{
            Data       = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
            PID        = 0
            Responding = $false
            CPU        = 0
            Handles    = 0
            Threads    = 0
            RAM_MB     = 0
            Private_MB = 0
            Status     = "OFFLINE"
        }
    }

    $Registro | Export-Csv `
        -Path $Log `
        -Append `
        -NoTypeInformation `
        -Encoding UTF8

    $Registro | Format-Table -AutoSize

    Start-Sleep -Seconds 30
}