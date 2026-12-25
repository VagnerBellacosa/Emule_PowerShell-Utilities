$Chave = "HKLM:\SOFTWARE\Microsoft\Windows\Windows Error Reporting\LocalDumps\emule.exe"

$Pasta = "C:\eMuleDumps"

New-Item -Path $Pasta -ItemType Directory -Force

New-Item -Path $Chave -Force

New-ItemProperty -Path $Chave `
    -Name DumpFolder `
    -PropertyType ExpandString `
    -Value $Pasta -Force

New-ItemProperty -Path $Chave `
    -Name DumpType `
    -PropertyType DWord `
    -Value 2 -Force

New-ItemProperty -Path $Chave `
    -Name DumpCount `
    -PropertyType DWord `
    -Value 5 -Force