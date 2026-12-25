# Bellacosa Mainframe | Operacao Mula Fenix | Windows PowerShell 5.1
param([Parameter(Mandatory)][string]$MetPath)
Import-Module (Join-Path (Split-Path -Parent $PSScriptRoot) 'RecoveryTools.psm1') -ErrorAction Stop
if (Get-Process emule -ErrorAction SilentlyContinue) { throw 'Feche o eMule.' }
Read-MetHeader $MetPath | Format-List
