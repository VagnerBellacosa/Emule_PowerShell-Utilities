# Bellacosa Mainframe | eMule Health Toolkit v1.0
# Windows PowerShell 5.1 | Diagnostico de leitura
param([string[]]$Pastas = @())
$p = Get-Process emule -ErrorAction SilentlyContinue | Select-Object -First 1
$identity = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = New-Object Security.Principal.WindowsPrincipal($identity)
[pscustomobject]@{
    ContaPowerShell=$identity.Name
    Elevado=$principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
} | Format-List
if ($p -and $p.Path) { $Pastas += Split-Path -Parent $p.Path }
$Pastas += @((Join-Path $env:LOCALAPPDATA 'eMule'),(Join-Path $env:APPDATA 'eMule'),(Join-Path $env:ProgramData 'eMule'))
foreach ($dir in ($Pastas | Select-Object -Unique)) {
    if (-not (Test-Path -LiteralPath $dir)) { Write-Host "Ausente: $dir"; continue }
    try {
        $acl = Get-Acl -LiteralPath $dir -ErrorAction Stop
        Write-Host "Caminho: $dir | Proprietario: $($acl.Owner)"
        $acl.Access | Select-Object IdentityReference,FileSystemRights,AccessControlType,IsInherited | Format-Table -AutoSize
    } catch { Write-Warning "Nao foi possivel obter ACL: $dir" }
}
Write-Host 'ACL lista permissoes e heranca; nao calcula acesso efetivo do token do eMule. Nenhum teste de escrita.'
