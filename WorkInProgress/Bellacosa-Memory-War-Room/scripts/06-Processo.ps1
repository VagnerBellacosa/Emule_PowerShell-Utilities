param([Parameter(Mandatory)][ValidateRange(0,2147483647)][int]$ProcessId)
$p=Get-CimInstance Win32_Process -Filter "ProcessId = $ProcessId"
if(!$p){Write-Warning 'PID nao encontrado';return}
$p | Select-Object ProcessId,ParentProcessId,Name,CreationDate,CommandLine | Format-List
