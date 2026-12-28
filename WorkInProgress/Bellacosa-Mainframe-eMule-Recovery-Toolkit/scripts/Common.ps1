# Shared helpers; use via dot-sourcing.
function Get-DefaultTemp { Join-Path $env:USERPROFILE 'Downloads\eMule\Temp' }
function Get-OutputFolder([string]$OutputDirectory) {
    if (-not $OutputDirectory) {
        $OutputDirectory = Join-Path (Join-Path $env:USERPROFILE 'Downloads') ('eMule-Recovery-' + (Get-Date -Format 'yyyyMMdd-HHmmss-fff'))
    }
    [void](New-Item -ItemType Directory -Path $OutputDirectory -Force -ErrorAction Stop)
    (Get-Item -LiteralPath $OutputDirectory -ErrorAction Stop).FullName
}
function Get-Triples([string]$Pasta) {
    if (-not (Test-Path -LiteralPath $Pasta -PathType Container)) { throw "Pasta inexistente: $Pasta" }
    $files = @(Get-ChildItem -LiteralPath $Pasta -File -Force -ErrorAction Stop)
    $bases = @($files | ForEach-Object { if ($_.Name -match '^(.+)\.part(?:\.met(?:\.bak)?)?$') { $Matches[1] } } | Sort-Object -Unique)
    foreach ($base in $bases) {
        $part = Join-Path $Pasta ($base + '.part')
        $m = Test-Path -LiteralPath ($part + '.met') -PathType Leaf
        $b = Test-Path -LiteralPath ($part + '.met.bak') -PathType Leaf
        $p = Test-Path -LiteralPath $part -PathType Leaf
        [PSCustomObject]@{ ID=$base; Path=$part; PART=$p; MET=$m; BAK=$b; FaltaPart=(-not $p -and ($m -or $b)) }
    }
}
function New-ED2KLink([string]$Nome, [uint64]$Tamanho, [string]$Hash) {
    if ([string]::IsNullOrWhiteSpace($Nome) -or $Tamanho -eq 0 -or $Hash -notmatch '^[0-9a-fA-F]{32}$' -or $Hash -match '^0{32}$') { return }
    $s = $Tamanho.ToString([Globalization.CultureInfo]::InvariantCulture)
    return ('ed2k://|file|{0}|{1}|{2}|/' -f [Uri]::EscapeDataString($Nome),$s,$Hash.ToUpperInvariant())
}
function Skip-MetBytes($Reader,[long]$Count) {
    if ($Count -lt 0 -or $Count -gt ($Reader.BaseStream.Length - $Reader.BaseStream.Position)) { throw 'Metadados truncados.' }
    $Reader.BaseStream.Position += $Count
}
function Read-MetText($Reader,[int]$Count) {
    $bytes = $Reader.ReadBytes($Count)
    if ($bytes.Length -ne $Count) { throw 'Texto truncado.' }
    try { $s = [Text.UTF8Encoding]::new($false,$true).GetString($bytes) }
    catch { $s = [Text.Encoding]::Default.GetString($bytes) }
    return $s.TrimStart([char]0xFEFF)
}
function Read-MetTag($Reader) {
    $t = $Reader.ReadByte()
    $id = -1
    if ($t -band 0x80) { $t = $t -band 0x7F; $id = $Reader.ReadByte() }
    else {
        $n = $Reader.ReadUInt16()
        if ($n -eq 1) { $id = $Reader.ReadByte() }
        else { Skip-MetBytes $Reader $n }
    }
    $v = $null
    switch ($t) {
        0x01 { Skip-MetBytes $Reader 16 }
        0x02 { $v = Read-MetText $Reader ($Reader.ReadUInt16()) }
        0x03 { $v = $Reader.ReadUInt32() }
        0x04 { Skip-MetBytes $Reader 4 }
        0x05 { Skip-MetBytes $Reader 1 }
        0x06 { Skip-MetBytes $Reader ([long][Math]::Floor($Reader.ReadUInt16()/8) + 1) }
        0x07 { Skip-MetBytes $Reader ($Reader.ReadUInt32()) }
        0x08 { $v = $Reader.ReadUInt16() }
        0x09 { $v = $Reader.ReadByte() }
        0x0B { $v = $Reader.ReadUInt64() }
        default {
            if ($t -ge 0x11 -and $t -le 0x20) { $v = Read-MetText $Reader ($t-0x10) }
            else { throw ('Tipo de tag nao suportado: 0x{0:X2}' -f $t) }
        }
    }
    [PSCustomObject]@{ ID=$id; Tipo=$t; Valor=$v }
}
function Read-MetRecord($Reader,[string]$Source,[int]$Index,[switch]$Part) {
    $hash=''; $name=''; $size=$null; $high=$null; $sizeType=$null; $err=''
    try {
        Skip-MetBytes $Reader 4
        $raw = $Reader.ReadBytes(16)
        if ($raw.Length -ne 16) { throw 'Hash truncado.' }
        $hash = [BitConverter]::ToString($raw).Replace('-','')
        Skip-MetBytes $Reader (16L * $Reader.ReadUInt16())
        $count = $Reader.ReadUInt32()
        if ($count -gt 1000000) { throw "Quantidade de tags suspeita: $count" }
        for ($i=0; $i -lt $count; $i++) {
            $tag = Read-MetTag $Reader
            if ($tag.ID -eq 1 -and $tag.Valor -is [string] -and -not $name) { $name = $tag.Valor }
            if ($tag.ID -eq 2 -and $tag.Tipo -in @(3,8,9,11)) { $size = [uint64]$tag.Valor; $sizeType=$tag.Tipo }
            if ($tag.ID -eq 0x3A -and $tag.Tipo -in @(3,8,9)) { $high=[uint64]$tag.Valor }
        }
        if ($null -ne $size -and $null -ne $high -and $sizeType -ne 11) {
            $size = [uint64]($size + $high * 4294967296L)
        }
    } catch { $err=$_.Exception.Message }
    $link = $null
    if (-not $err -and $null -ne $size) { $link = New-ED2KLink $name $size $hash }
    if (-not $link -and -not $err) { $err='Nome, tamanho ou hash ausente/invalido.' }
    [PSCustomObject]@{ Origem=$Source; Registro=$Index; Nome=$name; TamanhoBytes=$size; Hash=$hash; ED2K=$link; Erro=$err; ParseFalhou=($err -ne '' -and $err -ne 'Nome, tamanho ou hash ausente/invalido.') }
}
function Read-MetCatalog([string]$Path) {
    $s=$null; $r=$null
    try {
        $s=[IO.File]::Open($Path,[IO.FileMode]::Open,[IO.FileAccess]::Read,[IO.FileShare]::ReadWrite)
        $r=[IO.BinaryReader]::new($s)
        $version=$r.ReadByte()
        if ($version -in @(0xE0,0xE2) -and $Path -match '\.part\.met(?:\.bak)?$') {
            Read-MetRecord $r $Path 1 -Part
        } elseif ($version -in @(0x0E,0x0F) -and $Path -match 'known\.met(?:\.bak)?$') {
            $total=$r.ReadUInt32()
            if ($total -gt 10000000) { throw "Quantidade de registros suspeita: $total" }
            for ($j=1;$j -le $total;$j++) {
                $record=Read-MetRecord $r $Path $j
                $record
                # Sem o limite do registro, nao e seguro tentar pular tags desconhecidas.
                if ($record.ParseFalhou) { break }
            }
        } else { throw ('Formato/versao nao suportado: 0x{0:X2}' -f $version) }
    } catch {
        [PSCustomObject]@{Origem=$Path;Registro=0;Nome='';TamanhoBytes=$null;Hash='';ED2K='';Erro=$_.Exception.Message;ParseFalhou=$true}
    } finally { if ($r) { $r.Dispose() } elseif ($s) { $s.Dispose() } }
}
