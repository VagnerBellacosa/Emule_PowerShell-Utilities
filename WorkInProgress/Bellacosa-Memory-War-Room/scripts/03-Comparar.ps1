function Get-Foto {
 foreach($p in Get-Process){
  try {
   $inicio=$p.StartTime
   if(!$inicio){continue}
   [pscustomobject]@{Chave="$($p.Id):$($inicio.Ticks)";Nome=$p.ProcessName;Id=$p.Id;WS=$p.WorkingSet64;Priv=$p.PrivateMemorySize64}
  } catch {continue}
 }
}
$antes=Get-Foto
[void](Read-Host 'Faca a limpeza manual ou aguarde sem intervir (controle). Pressione ENTER')
Start-Sleep -Seconds 3
$indice=@{}
foreach($p in Get-Foto){$indice[$p.Chave]=$p}
$resultado=foreach($a in $antes){
 $d=$indice[$a.Chave]
 if($d){
  [pscustomobject]@{
   Processo=$a.Nome;PID=$a.Id
   Antes_MB=[math]::Round($a.WS/1MB,2)
   Depois_MB=[math]::Round($d.WS/1MB,2)
   Reducao_RAM_MB=[math]::Round(($a.WS-$d.WS)/1MB,2)
   Reducao_Private_MB=[math]::Round(($a.Priv-$d.Priv)/1MB,2)
  }
 }
}
$resultado | Sort-Object Reducao_RAM_MB -Descending | Select-Object -First 30 | Format-Table -AutoSize
