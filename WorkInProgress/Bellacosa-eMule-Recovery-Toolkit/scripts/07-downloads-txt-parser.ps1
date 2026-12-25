# Bellacosa Mainframe | Operacao Mula Fenix | Windows PowerShell 5.1
param([string[]]$Arquivos=@(),[string]$CsvPath)
if (-not $Arquivos.Count) {
 $dirs=@((Join-Path $env:ProgramFiles 'eMule'),(Join-Path $env:LOCALAPPDATA 'eMule'),(Join-Path $env:APPDATA 'eMule'),(Join-Path $env:ProgramData 'eMule'),(Join-Path $env:USERPROFILE 'Downloads\eMule'))
 $pf86=[Environment]::GetEnvironmentVariable('ProgramFiles(x86)')
 if ($pf86) {$dirs+=Join-Path $pf86 'eMule'}
 $Arquivos=@(foreach ($dir in $dirs) {
  if (Test-Path -LiteralPath $dir -PathType Container) {
   Get-ChildItem -LiteralPath $dir -File -Recurse -ErrorAction SilentlyContinue | Where-Object {$_.Name -in @('downloads.txt','downloads.bak')} | Select-Object -ExpandProperty FullName
  }
 })
}
$rows=@(foreach ($path in ($Arquivos | Select-Object -Unique)) {
 foreach ($line in (Get-Content -LiteralPath $path -ErrorAction Stop)) {
  $part=if ($line -match '(?i)\b(\d+\.part)(?:\.met)?\b') {$Matches[1]} else {''}
  foreach ($m in [regex]::Matches($line,'(?i)ed2k://\|file\|([^|]+)\|(\d+)\|([0-9a-f]{32})\|[^\r\n]*?/')) {
   [pscustomobject]@{Origem=$path;Part=$part;Nome=$m.Groups[1].Value;TamanhoBytes=$m.Groups[2].Value;Hash=$m.Groups[3].Value.ToUpperInvariant();Link=$m.Value}
  }
 }
})
$rows | Format-Table Part,Nome,TamanhoBytes,Hash -AutoSize
if ($CsvPath) {$rows | Export-Csv -LiteralPath $CsvPath -Delimiter ';' -NoTypeInformation -Encoding UTF8 -NoClobber}
Write-Host 'Links locais: nao sao abertos automaticamente.'
