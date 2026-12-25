$WER = "C:\ProgramData\Microsoft\Windows\WER"

Get-ChildItem $WER -Recurse -File `
    -ErrorAction SilentlyContinue |
Where-Object {
    $_.FullName -match 'emule'
} |
Select-Object Name, Length, LastWriteTime, FullName |
Format-List