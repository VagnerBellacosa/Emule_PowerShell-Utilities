# Bellacosa Mainframe | Operacao Mula Fenix | Windows PowerShell 5.1
param([string]$Temp=(Join-Path $env:USERPROFILE 'Downloads\eMule\Temp'),[string]$CsvPath)
Import-Module (Join-Path (Split-Path -Parent $PSScriptRoot) 'RecoveryTools.psm1') -ErrorAction Stop
$Temp=Confirm-Temp $Temp

$rows=@(Get-ChildItem -LiteralPath $Temp -File | Where-Object Name -match '\.part\.met(\.bak)?$' | ForEach-Object {
 $head=Read-MetHeader $_.FullName
 $part=$_.FullName -replace '\.met(\.bak)?$',''
 $head | Add-Member -NotePropertyName PartExiste -NotePropertyValue (Test-Path -LiteralPath $part -PathType Leaf) -PassThru
})
$rows | Format-Table Arquivo,Hash,Versao,HashesParciais,PartExiste,Status -AutoSize
if ($CsvPath) { $rows | Export-Csv -LiteralPath $CsvPath -Delimiter ';' -NoTypeInformation -Encoding UTF8 -NoClobber }
