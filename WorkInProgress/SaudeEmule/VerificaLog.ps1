Get-WinEvent -FilterHashtable @{
    LogName   = 'Application'
    StartTime = (Get-Date).AddHours(-24)
} -ErrorAction SilentlyContinue |
Where-Object {
    $_.Message -match 'emule|MFC|improper|BEX'
} |
Format-List TimeCreated, Id, ProviderName, Message
