$o=Get-CimInstance Win32_OperatingSystem
[pscustomobject]@{
 Total_GB=[math]::Round($o.TotalVisibleMemorySize/1MB,2)
 Disponivel_GB=[math]::Round($o.FreePhysicalMemory/1MB,2)
 Usada_GB=[math]::Round(($o.TotalVisibleMemorySize-$o.FreePhysicalMemory)/1MB,2)
 Uso_Percentual=[math]::Round(100*(1-$o.FreePhysicalMemory/$o.TotalVisibleMemorySize),2)
} | Format-List
