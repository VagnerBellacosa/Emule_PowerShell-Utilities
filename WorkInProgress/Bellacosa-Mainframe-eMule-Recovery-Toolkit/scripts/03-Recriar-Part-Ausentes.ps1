param([string]$Pasta,[string]$Saida,[switch]$Criar)
$ErrorActionPreference='Stop'
. "$PSScriptRoot\Common.ps1"
if (-not $Pasta) { $Pasta=Get-DefaultTemp }
if ($Criar -and (Get-Process -Name emule -ErrorAction SilentlyContinue)) { throw 'Feche o eMule antes de usar -Criar.' }
$triples=@(Get-Triples $Pasta)
$i=0
$rows=@(foreach ($row in $triples) {
    $i++; $state='EXISTENTE'; $msg=''
    try {
        if ($row.FaltaPart) {
            $state='AUSENTE'
            if ($Criar) {
                if (Get-Process -Name emule -ErrorAction SilentlyContinue) { throw 'eMule em execucao.' }
                $state='ERRO'
                for ($trial=1;$trial -le 3;$trial++) {
                    try {
                        $f=[IO.File]::Open($row.Path,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
                        $f.Dispose()
                        $state='CRIADO'; $msg='0 bytes'; break
                    } catch {
                        $msg=$_.Exception.Message
                        if ([IO.File]::Exists($row.Path)) { $state='EXISTENTE'; break }
                        if ($trial -lt 3) { Start-Sleep -Milliseconds 200 }
                    }
                }
            }
        }
    } catch { $state='ERRO'; $msg=$_.Exception.Message }
    Write-Host ("[{0}/{1}] {2}: {3} {4}" -f $i,$triples.Count,$row.ID,$state,$msg)
    [PSCustomObject]@{ID=$row.ID;Path=$row.Path;Antes=$row.PART;MET=$row.MET;BAK=$row.BAK;Situacao=$state;Mensagem=$msg}
})
$rows | Group-Object Situacao | Format-Table Name,Count
if ($Saida) { $out=Get-OutputFolder $Saida; $rows | Export-Csv -LiteralPath (Join-Path $out 'recriacao.csv') -NoTypeInformation -Encoding UTF8 }
if (-not $Criar) { Write-Host 'SIMULACAO: nenhum PART criado. Use -Criar para executar.' }
else { Write-Host 'Novos PART vazios nao recuperam os dados antigos. Nenhum existente foi sobrescrito.' }
