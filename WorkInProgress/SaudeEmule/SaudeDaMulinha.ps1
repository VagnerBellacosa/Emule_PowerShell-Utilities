Get-Process emule |
Select-Object Id, Responding, CPU, Handles,
    @{N='Threads';E={$_.Threads.Count}},
    @{N='RAM_MB';E={
        [math]::Round($_.WorkingSet64 / 1MB, 2)
    }},
    @{N='Private_MB';E={
        [math]::Round($_.PrivateMemorySize64 / 1MB, 2)
    }} |
Format-List
