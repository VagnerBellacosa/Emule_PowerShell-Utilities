param([switch]$Controle)
$ErrorActionPreference='Stop'
$dir=Join-Path (Split-Path $PSScriptRoot -Parent) 'resultados'
New-Item -Path $dir -ItemType Directory -Force | Out-Null
$modo=if($Controle){'controle'}else{'manual'}
$file=Join-Path $dir ("RAM_{0}_{1}.csv" -f $modo,(Get-Date -Format 'yyyyMMdd_HHmmss_fff'))
function Get-MB($lista,$campo){
 $s=0.0
 foreach($item in $lista){$s+=$item.$campo}
 [math]::Round($s/1MB,2)
}
Write-Host "Modo: $modo | CSV: $file"
$timer=[Diagnostics.Stopwatch]::StartNew()
$aviso=$false;$ativo=$false
while($timer.Elapsed.TotalSeconds -lt 120){
 $t=[math]::Round($timer.Elapsed.TotalSeconds,1)
 if($t -ge 20 -and !$aviso){
  $aviso=$true
  if($Controle){Write-Host 'Controle: nao limpe a RAM.'}else{Write-Host 'Execute a limpeza manual agora.' -ForegroundColor Yellow}
 }
 if($t -ge 60 -and !$ativo){$ativo=$true;Write-Host 'Retome a atividade nas abas.'}
 $m=Get-CimInstance Win32_PerfFormattedData_PerfOS_Memory
 $cpu=Get-CimInstance Win32_PerfFormattedData_PerfOS_Processor -Filter "Name='_Total'"
 $ps=Get-Process
 $chrome=@($ps | Where-Object ProcessName -eq chrome)
 $mula=@($ps | Where-Object ProcessName -eq emule)
 $gpt=@($ps | Where-Object ProcessName -like '*ChatGPT*')
 $r=[pscustomobject]@{
  Hora=Get-Date -Format 'HH:mm:ss';Segundos=$t;Modo=$modo
  Fase=if($ativo){'ATIVA'}elseif($aviso){'PASSIVA'}else{'BASELINE'}
  Disponivel_MB=$m.AvailableMBytes;Commit_MB=[math]::Round($m.CommittedBytes/1MB,2)
  Cache_MB=[math]::Round($m.CacheBytes/1MB,2);PageFaults_S=$m.PageFaultsPersec
  PagesInput_S=$m.PagesInputPersec;PagesOutput_S=$m.PagesOutputPersec
  PageReads_S=$m.PageReadsPersec;PageWrites_S=$m.PageWritesPersec
  CPU_Percent=$cpu.PercentProcessorTime;Chrome_MB=Get-MB $chrome WorkingSet64
  Chrome_Private_MB=Get-MB $chrome PrivateMemorySize64;Chrome_Processos=$chrome.Count
  eMule_MB=Get-MB $mula WorkingSet64;ChatGPT_MB=Get-MB $gpt WorkingSet64;Total_Processos=$ps.Count
 }
 $r | Export-Csv -Path $file -Append -Delimiter ';' -Encoding UTF8 -NoTypeInformation
 Write-Host ('{0}s | Disponivel: {1} MB | Chrome: {2} MB | PF/s: {3} | Input/s: {4} | CPU: {5}%' -f $t,$r.Disponivel_MB,$r.Chrome_MB,$r.PageFaults_S,$r.PagesInput_S,$r.CPU_Percent)
 Start-Sleep -Seconds 2
}
Write-Host "Concluido: $file"
