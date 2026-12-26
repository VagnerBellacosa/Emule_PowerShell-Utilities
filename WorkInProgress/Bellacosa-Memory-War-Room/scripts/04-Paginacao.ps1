Get-CimInstance Win32_PerfFormattedData_PerfOS_Memory | Select-Object AvailableMBytes,PercentCommittedBytesInUse,PagesPersec,PagesInputPersec,PagesOutputPersec,PageReadsPersec,PageWritesPersec,PageFaultsPersec,
 @{N='Cache_MB';E={[math]::Round($_.CacheBytes/1MB,2)}},
 @{N='Committed_GB';E={[math]::Round($_.CommittedBytes/1GB,2)}} | Format-List
