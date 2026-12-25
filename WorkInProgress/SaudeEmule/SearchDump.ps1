Get-ChildItem `
    "C:\ProgramData\Microsoft\Windows\WER" `
    -Recurse -File `
    -ErrorAction SilentlyContinue |
Where-Object {
    $_.Extension -in '.dmp', '.mdmp', '.hdmp'
} |
Select-Object Name, Length, LastWriteTime, FullName |
Format-List