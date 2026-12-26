# Execute os comandos separadamente para investigar a colagem multilinha.
Get-Module PSReadLine
Get-Module PSReadLine -ListAvailable
if (Get-Command Get-PSReadLineOption -ErrorAction SilentlyContinue) {
    Get-PSReadLineOption
}
Get-Host
# Teste opcional, apenas na sessao interativa atual:
# Remove-Module PSReadLine
# Repita 04-Teste-Planetas.ps1 por colagem direta.
# Import-Module PSReadLine
# Ou abra uma nova sessao.
