# Bellacosa Mainframe | Operacao Mula Fenix | Windows PowerShell 5.1

function Confirm-Temp {
 param([string]$Temp)
 if (Get-Process emule -ErrorAction SilentlyContinue) { throw 'Feche o eMule antes da auditoria.' }
 $dir=Get-Item -LiteralPath $Temp -ErrorAction Stop
 if (-not $dir.PSIsContainer) { throw 'Informe uma pasta.' }
 $dir.FullName
}
function Read-MetHeader {
 param([string]$Path)
 $reader=$null; $version=$null; $hash=$null; $count=$null
 $status='INDETERMINADO'; $detail=''
 try {
  $reader=New-Object System.IO.BinaryReader([IO.File]::OpenRead($Path))
  $version=$reader.ReadByte()
  if ($version -notin @(0xE0,0xE2)) { throw 'Formato nao suportado' }
  $null=$reader.ReadUInt32()
  $bytes=$reader.ReadBytes(16)
  if ($bytes.Length -ne 16) { throw 'Hash incompleto' }
  $hash=[BitConverter]::ToString($bytes).Replace('-','')
  if ($hash -match '^0{32}$') { throw 'Hash zerado' }
  $count=$reader.ReadUInt16()
  if ($reader.BaseStream.Length -lt (27+16*$count)) { throw 'Cabecalho truncado' }
  $null=$reader.BaseStream.Seek((16L*$count),[IO.SeekOrigin]::Current)
  $tags=$reader.ReadUInt32()
  if (($reader.BaseStream.Length-$reader.BaseStream.Position) -lt (2L*$tags)) { throw 'Contagem de tags incompativel' }
  $status='CABECALHO LEGIVEL'
 } catch { $detail=$_.Exception.Message }
 finally { if ($reader) { $reader.Dispose() } }
 [pscustomobject]@{Arquivo=[IO.Path]::GetFileName($Path);Caminho=$Path;Versao=$(if ($null -ne $version) {'0x{0:X2}' -f $version});Hash=$hash;HashesParciais=$count;Status=$status;Detalhe=$detail}
}
function Get-TempInventory {
 param([string]$Temp)
 foreach ($f in (Get-ChildItem -LiteralPath $Temp -Filter '*.part' -File | Sort-Object Name)) {
  $m=Test-Path -LiteralPath ($f.FullName+'.met') -PathType Leaf
  $b=Test-Path -LiteralPath ($f.FullName+'.met.bak') -PathType Leaf
  $status=if ($m -and $b) {'MET E BACKUP PRESENTES'} elseif ($m) {'SEM BACKUP'} elseif ($b) {'CANDIDATO A RECUPERACAO'} else {'ORFAO'}
  [pscustomobject]@{Arquivo=$f.Name;Caminho=$f.FullName;TamanhoBytes=$f.Length;TamanhoMB=[math]::Round($f.Length/1MB,2);MET=$m;BAK=$b;Status=$status;Alteracao=$f.LastWriteTime}
 }
}
function Get-RecoveryPlan {
 param([string]$Temp)
 foreach ($item in (Get-TempInventory $Temp | Where-Object {$_.BAK -and -not $_.MET})) {
  $head=Read-MetHeader ($item.Caminho+'.met.bak')
  [pscustomobject]@{Arquivo=$item.Arquivo;TamanhoBytes=$item.TamanhoBytes;Hash=$head.Hash;Versao=$head.Versao;Status=$head.Status;Detalhe=$head.Detalhe;Origem=$item.Caminho+'.met.bak';Destino=$item.Caminho+'.met'}
 }
}
Export-ModuleMember -Function Confirm-Temp,Read-MetHeader,Get-TempInventory,Get-RecoveryPlan
