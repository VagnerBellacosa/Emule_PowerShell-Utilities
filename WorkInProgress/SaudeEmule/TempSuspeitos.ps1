$Temp = "C:\Users\vagne\Downloads\eMule\Temp"

Get-ChildItem $Temp -File |
Where-Object {
    $_.Name -match '\.part\.met(\.bak)?$'
} |
Sort-Object Length |
Select-Object Name, Length, LastWriteTime |
Format-Table -AutoSize
