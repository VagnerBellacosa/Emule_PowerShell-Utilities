# Bellacosa Mainframe | eMule Health Toolkit v1.0
# Windows PowerShell 5.1 | Diagnostico de leitura
param([ValidateRange(1,365)][int]$Dias=7,[ValidateRange(1,500)][int]$Limite=30)
$since = (Get-Date).AddDays(-$Dias)
try {
    $events = @(Get-WinEvent -FilterHashtable @{LogName='Application';Id=1000,1001,1002;StartTime=$since} -ErrorAction Stop |
        Where-Object { $_.Message -match '(?i)emule\.exe' } |
        Select-Object -First $Limite)
} catch {
    if ($_.FullyQualifiedErrorId -like 'NoMatchingEventsFound*') { $events=@() }
    else { Write-Warning "Consulta de eventos falhou: $($_.Exception.Message)"; return }
}
if (-not $events.Count) { Write-Host 'Nenhum evento de falha encontrado na janela consultada.'; return }
$events | Select-Object TimeCreated,Id,ProviderName,LevelDisplayName,Message | Format-List
Write-Host '1000/1001/1002: candidatos a falha, WER ou travamento. Analise mensagem e recorrencia; ausencia nao prova estabilidade.'
