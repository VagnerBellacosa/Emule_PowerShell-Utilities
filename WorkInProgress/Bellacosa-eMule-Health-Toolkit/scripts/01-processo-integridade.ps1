# Bellacosa Mainframe | eMule Health Toolkit v1.0
# Windows PowerShell 5.1 | Diagnostico de leitura
[CmdletBinding()]
param([string]$Executavel)
$ErrorActionPreference = 'Stop'
$Processos = @(Get-Process emule -ErrorAction SilentlyContinue)
if ($Processos.Count -eq 0) { Write-Warning 'eMule nao esta em execucao.' }
foreach ($p in $Processos) {
    $owner = $null
    try {
        $cim = Get-CimInstance Win32_Process -Filter "ProcessId=$($p.Id)"
        $owner = Invoke-CimMethod -InputObject $cim -MethodName GetOwner
    } catch { Write-Warning "Proprietario do PID $($p.Id) indisponivel." }
    [pscustomobject]@{
        PID = $p.Id
        Processo = $p.ProcessName
        Caminho = $p.Path
        Inicio = $p.StartTime
        Respondendo = $p.Responding
        Conta = $(if ($owner -and $owner.ReturnValue -eq 0) { "$($owner.Domain)\$($owner.User)" } else { 'Indisponivel' })
    } | Format-List
}
if (-not $Executavel -and $Processos.Count) { $Executavel = $Processos[0].Path }
if (-not $Executavel) { Write-Warning 'Informe -Executavel para auditar o arquivo com eMule fechado.'; return }
$item = Get-Item -LiteralPath $Executavel
$sig = Get-AuthenticodeSignature -LiteralPath $item.FullName
$hash = Get-FileHash -LiteralPath $item.FullName -Algorithm SHA256
[pscustomobject]@{
    Arquivo = $item.FullName
    Versao = $item.VersionInfo.FileVersion
    Produto = $item.VersionInfo.ProductName
    SHA256 = $hash.Hash
    Assinatura = $sig.Status
    Signatario = $(if ($sig.SignerCertificate) { $sig.SignerCertificate.Subject } else { 'Sem certificado' })
} | Format-List
Write-Host 'Hash identifica a versao; assinatura ausente nao comprova malware.'
