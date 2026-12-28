param([Parameter(Mandatory)][string[]]$Csv,[string]$Saida,[string]$Hash)
$ErrorActionPreference='Stop'
. "$PSScriptRoot\Common.ps1"
if ($Hash -and $Hash -notmatch '^[0-9A-Fa-f]{32}$') { throw 'Informe 32 caracteres hexadecimais.' }
$all=@(foreach ($f in $Csv) { Import-Csv -LiteralPath $f })
$all=@($all | Where-Object { $_.Hash -match '^[0-9A-Fa-f]{32}$' -and (-not $Hash -or $_.Hash -eq $Hash) })
$valid=@(foreach ($r in $all) {
    $size=[uint64]0
    if (-not $r.Erro -and [uint64]::TryParse([string]$r.TamanhoBytes,[ref]$size)) {
        $link=New-ED2KLink $r.Nome $size $r.Hash
        if ($link) { [PSCustomObject]@{Origem=$r.Origem;Nome=$r.Nome;TamanhoBytes=$size;Hash=$r.Hash.ToUpperInvariant();ED2K=$link} }
    }
})
$out=Get-OutputFolder $Saida
$conflicts=@(); $resolved=@()
foreach ($group in ($valid | Group-Object Hash)) {
    $sizes=@($group.Group | Select-Object -ExpandProperty TamanhoBytes -Unique)
    if ($sizes.Count -gt 1) { $conflicts+=@($group.Group); continue }
    $resolved+=($group.Group | Select-Object -First 1)
}
$resolved | Export-Csv -LiteralPath (Join-Path $out 'recuperados.csv') -NoTypeInformation -Encoding UTF8
$conflicts | Export-Csv -LiteralPath (Join-Path $out 'conflitos.csv') -NoTypeInformation -Encoding UTF8
$missing=@($all | Where-Object { $_.Hash -notin @($resolved.Hash) })
$missing | Export-Csv -LiteralPath (Join-Path $out 'pendentes.csv') -NoTypeInformation -Encoding UTF8
[IO.File]::WriteAllLines((Join-Path $out 'links-unificados.txt'),[string[]]@($resolved.ED2K | Where-Object { $_ }),[Text.UTF8Encoding]::new($false))
Write-Host ("Links unicos: {0} | Registros em conflito: {1} | Pendentes: {2}" -f $resolved.Count,$conflicts.Count,$missing.Count)
Write-Host "Saida: $out"
