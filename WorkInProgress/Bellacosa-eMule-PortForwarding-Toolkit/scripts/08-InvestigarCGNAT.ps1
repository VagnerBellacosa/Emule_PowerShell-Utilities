[CmdletBinding()]
param([switch]$ConsultarIPPublico,[switch]$MostrarIP)
# Consulta externa opcional: o provedor da API recebe seu IP publico.
if ($ConsultarIPPublico) {
    try {
        $public = [string](Invoke-RestMethod -Uri 'https://api.ipify.org' -TimeoutSec 15 -ErrorAction Stop)
        if ($MostrarIP) { Write-Host "IPv4 observado externamente: $public" }
        else { Write-Host 'IPv4 externo obtido (oculto). Use -MostrarIP apenas localmente.' }
    } catch { Write-Warning "Consulta externa falhou: $($_.Exception.Message)" }
}
Write-Host 'Traceroute: contem enderecos reais; nao publique a saida sem revisar.'
tracert.exe -4 -d -h 8 8.8.8.8
