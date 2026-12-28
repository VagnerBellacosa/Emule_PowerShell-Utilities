param([string[]]$Pastas=@(),[string]$Saida)
$ErrorActionPreference='Stop'
. "$PSScriptRoot\Common.ps1"
if (-not $Pastas) {
    $Pastas=@((Join-Path $env:USERPROFILE 'Downloads\eMule'),(Join-Path $env:LOCALAPPDATA 'eMule'),(Join-Path $env:APPDATA 'eMule'),(Join-Path $env:ProgramData 'eMule'),(Join-Path $env:ProgramFiles 'eMule'))
    if (${env:ProgramFiles(x86)}) { $Pastas += Join-Path ${env:ProgramFiles(x86)} 'eMule' }
}
$names=@('downloads.txt','downloads.bak','known.met','known.met.bak','known2_64.met','cancelled.met','canceled.met','emule.log')
$files=@(foreach ($p in ($Pastas | Sort-Object -Unique)) {
    if (Test-Path -LiteralPath $p -PathType Container) {
        Get-ChildItem -LiteralPath $p -Recurse -File -Force -ErrorAction Continue | Where-Object { $_.Name -in $names -or $_.Extension -eq '.emulecollection' }
    }
})
$files=$files | Sort-Object FullName -Unique
$files | Select-Object FullName,Length,LastWriteTime | Format-Table -AutoSize
$rows=@(foreach ($f in $files | Where-Object Name -in @('downloads.txt','downloads.bak','emule.log')) {
    try {
        $content=Get-Content -LiteralPath $f.FullName -Raw -ErrorAction Stop
        foreach ($match in [regex]::Matches([string]$content,'ed2k://\|file\|([^|\r\n]+)\|(\d+)\|([0-9A-Fa-f]{32})\|','IgnoreCase')) {
            $size=0L
            $parsed=[uint64]0
            if ([uint64]::TryParse($match.Groups[2].Value,[ref]$parsed)) {
                $size=$parsed
                $name=[Uri]::UnescapeDataString($match.Groups[1].Value)
                $hash=$match.Groups[3].Value.ToUpperInvariant()
                $link=New-ED2KLink $name $size $hash
                if ($link) { [PSCustomObject]@{Origem=$f.FullName;Nome=$name;TamanhoBytes=$size;Hash=$hash;ED2K=$link;Erro=''} }
            }
        }
    } catch { Write-Warning "$($f.FullName): $($_.Exception.Message)" }
})
$out=Get-OutputFolder $Saida
$files | Select-Object FullName,Length,LastWriteTime | Export-Csv -LiteralPath (Join-Path $out 'catalogos.csv') -NoTypeInformation -Encoding UTF8
$rows | Export-Csv -LiteralPath (Join-Path $out 'metadados-texto.csv') -NoTypeInformation -Encoding UTF8
[IO.File]::WriteAllLines((Join-Path $out 'links-texto.txt'),[string[]]@($rows | Select-Object -ExpandProperty ED2K -Unique),[Text.UTF8Encoding]::new($false))
Write-Host "Saida: $out"
