param([ValidateRange(1,10000)][int]$Top=25)
Get-Process | Sort-Object WorkingSet64 -Descending | Select-Object -First $Top Id,ProcessName,
 @{N='RAM_MB';E={[math]::Round($_.WorkingSet64/1MB,2)}},
 @{N='Private_MB';E={[math]::Round($_.PrivateMemorySize64/1MB,2)}},
 Handles,@{N='Threads';E={$_.Threads.Count}} | Format-Table -AutoSize
