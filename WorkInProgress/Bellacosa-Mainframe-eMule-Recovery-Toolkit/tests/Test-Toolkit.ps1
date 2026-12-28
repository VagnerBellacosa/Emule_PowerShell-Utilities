$ErrorActionPreference='Stop'
$root=Split-Path -Parent $PSScriptRoot
. "$root/scripts/Common.ps1"
function Assert($Condition,[string]$Message) { if (-not $Condition) { throw "FAIL: $Message" } }
function Write-Record($w,[string]$Name,[uint64]$Size,[byte[]]$Hash,[switch]$Large) {
    $w.Write([uint32]0)
    $w.Write($Hash)
    $w.Write([uint16]0)
    $w.Write([uint32]2)
    $data=[Text.Encoding]::UTF8.GetBytes($Name)
    $w.Write([byte]2); $w.Write([uint16]1); $w.Write([byte]1); $w.Write([uint16]$data.Length); $w.Write($data)
    if ($Large) { $w.Write([byte]11); $w.Write([uint16]1); $w.Write([byte]2); $w.Write([uint64]$Size) }
    else { $w.Write([byte]3); $w.Write([uint16]1); $w.Write([byte]2); $w.Write([uint32]$Size) }
}
function Write-Part([string]$Path,[string]$Name,[uint64]$Size,[byte[]]$Hash,[switch]$Large) {
    $w=[IO.BinaryWriter]::new([IO.File]::Open($Path,[IO.FileMode]::CreateNew))
    try {
        if ($Large) { $w.Write([byte]0xE2) } else { $w.Write([byte]0xE0) }
        Write-Record $w $Name $Size $Hash -Large:$Large
    } finally { $w.Dispose() }
}
$tmp=Join-Path ([IO.Path]::GetTempPath()) ('emule-toolkit-test-'+[guid]::NewGuid())
[void](New-Item -ItemType Directory -Path $tmp)
try {
    $h=[byte[]](1..16); $h2=[byte[]](17..32)
    $part=Join-Path $tmp '001.part.met'
    Write-Part $part 'Teste public domain.bin' 1234 $h
    Write-Part (Join-Path $tmp '002.part.met.bak') 'Grande.bin' 5000000000 $h2 -Large
    Write-Part (Join-Path $tmp '003.part.met') '' 0 $h
    $r=Read-MetCatalog $part
    Assert ($r.Nome -eq 'Teste public domain.bin' -and $r.TamanhoBytes -eq 1234 -and $r.ED2K -match 'Teste%20public%20domain.bin\|1234\|') 'E0'
    $large=Read-MetCatalog (Join-Path $tmp '002.part.met.bak')
    Assert ($large.TamanhoBytes -eq 5000000000 -and $large.ED2K) 'E2'
    $bad=Read-MetCatalog (Join-Path $tmp '003.part.met')
    Assert (-not $bad.ED2K -and $bad.Hash -and $bad.Erro) 'Incomplete record never creates link'
    $known=Join-Path $tmp 'known.met'
    $w=[IO.BinaryWriter]::new([IO.File]::Open($known,[IO.FileMode]::CreateNew))
    try {
        $w.Write([byte]0x0F); $w.Write([uint32]2)
        Write-Record $w 'Teste.bin' 1234 $h
        Write-Record $w 'Grande.bin' 5000000000 $h2 -Large
    } finally { $w.Dispose() }
    $kr=@(Read-MetCatalog $known)
    Assert ($kr.Count -eq 2 -and $kr[1].TamanhoBytes -eq 5000000000) 'known.met multiple records'
    [IO.File]::WriteAllBytes((Join-Path $tmp '001.part'),[byte[]](9,8,7))
    $before=[IO.File]::ReadAllBytes((Join-Path $tmp '001.part'))
    & "$root/scripts/03-Recriar-Part-Ausentes.ps1" -Pasta $tmp
    Assert (-not (Test-Path (Join-Path $tmp '002.part'))) 'Dry-run creates nothing'
    & "$root/scripts/03-Recriar-Part-Ausentes.ps1" -Pasta $tmp -Criar
    Assert ((Test-Path (Join-Path $tmp '002.part')) -and (Get-Item (Join-Path $tmp '002.part')).Length -eq 0) 'Missing PART recreated'
    Assert (([BitConverter]::ToString([IO.File]::ReadAllBytes((Join-Path $tmp '001.part')))) -eq ([BitConverter]::ToString($before))) 'Existing PART preserved'
    & "$root/scripts/03-Recriar-Part-Ausentes.ps1" -Pasta $tmp -Criar
    $out=Join-Path $tmp 'out'
    & "$root/scripts/02-Extrair-ED2K.ps1" -Pasta $tmp -KnownMet $known -Saida $out
    $result=@(Import-Csv (Join-Path $out 'metadados.csv'))
    Assert (@($result | Where-Object ED2K).Count -eq 4) 'Extraction includes both part and known catalogs'
    $texts=Join-Path $tmp 'texto'
    [IO.File]::WriteAllText((Join-Path $tmp 'downloads.txt'),$r.ED2K)
    & "$root/scripts/04-Localizar-Catalogos.ps1" -Pastas @($tmp) -Saida $texts
    $joined=Join-Path $tmp 'joined'
    & "$root/scripts/05-Consolidar-ED2K.ps1" -Csv @((Join-Path $out 'metadados.csv'),(Join-Path $texts 'metadados-texto.csv')) -Saida $joined
    Assert (@(Get-Content (Join-Path $joined 'links-unificados.txt')).Count -eq 2) 'Unique by hash and size'
    Write-Host 'PASS: all synthetic tests'
} finally {
    # Remove only the unique synthetic fixture directory created above.
    Remove-Item -LiteralPath $tmp -Recurse -Force
}
