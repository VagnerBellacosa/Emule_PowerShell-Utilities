# Bellacosa Mainframe | eMule Health Toolkit v1.0
# Windows PowerShell 5.1 | Diagnostico de leitura
[CmdletBinding()]
param([string]$TempDir,[string]$IncomingDir,[string]$PreferencesIni,[string]$Executavel,[string]$OutputPath)
if (-not $OutputPath) { $OutputPath=Join-Path (Get-Location) ("eMule-saude-{0}.txt" -f (Get-Date -Format 'yyyyMMdd-HHmmss')) }
$sections = @(
    @{File='01-processo-integridade.ps1';Args=@{}},
    @{File='02-recursos-processo.ps1';Args=@{Intervalo=2;Amostras=3}},
    @{File='03-conexoes-tcp-udp.ps1';Args=@{}},
    @{File='04-firewall-permissoes-rede.ps1';Args=@{}},
    @{File='05-permissoes-arquivos.ps1';Args=@{Pastas=@(@($TempDir,$IncomingDir) | Where-Object { $_ })}},
    @{File='06-configuracao-emule.ps1';Args=@{PreferencesIni=$PreferencesIni}},
    @{File='07-disco-e-fila-temporaria.ps1';Args=@{TempDir=$TempDir;IncomingDir=$IncomingDir}},
    @{File='08-eventos-falhas.ps1';Args=@{Dias=7;Limite=15}},
    @{File='09-rede-e-protecao.ps1';Args=@{}}
)
if ($Executavel) { $sections[0].Args.Executavel=$Executavel; $sections[3].Args.Executavel=$Executavel }
if (Test-Path -LiteralPath $OutputPath) { throw 'Arquivo de relatorio ja existe. Escolha outro caminho.' }
$log = New-Object 'System.Collections.Generic.List[string]'
$log.Add("BELLACOSA EMULE HEALTH TOOLKIT | $(Get-Date -Format o)")
$log.Add('Relatorio local; pode conter IPs, caminhos, nomes de contas e detalhes de eventos. Revise antes de compartilhar.')
foreach ($section in $sections) {
    $log.Add("")
    $log.Add("========== $($section.File) ==========")
    $script = Join-Path $PSScriptRoot $section.File
    $params = $section.Args
    try {
        $result = & $script @params *>&1 | Out-String -Width 220
        $log.Add($result)
    } catch { $log.Add("ERRO: $($_.Exception.Message)") }
}
$log.Add('Resultado: evidencias coletadas; nao representa certificacao de saude, acesso externo ou ausencia de malware.')
$log | Out-File -LiteralPath $OutputPath -Encoding utf8 -NoClobber -ErrorAction Stop
Write-Host "Relatorio salvo: $OutputPath" -ForegroundColor Cyan
