# Windows PowerShell 5.1 - somente processos do Chrome na sessao atual
$ErrorActionPreference = 'Stop'
if (-not ('Bellacosa.Trim' -as [type])) {
    Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
namespace Bellacosa {
    public static class Trim {
        [DllImport("psapi.dll", SetLastError=true)]
        public static extern bool EmptyWorkingSet(IntPtr hProcess);
    }
}
'@
}
$sessao = (Get-Process -Id $PID).SessionId
Write-Host 'Chrome: primeira limpeza agora; intervalo de 120 s. Ctrl+C para sair.'
while ($true) {
    $ok = 0; $falhas = 0
    foreach ($p in (Get-Process -Name chrome -ErrorAction SilentlyContinue)) {
        try {
            if ($p.SessionId -ne $sessao) { continue }
            if ([Bellacosa.Trim]::EmptyWorkingSet($p.Handle)) { $ok++ }
            else { $falhas++ }
        } catch { $falhas++ }
        finally { $p.Dispose() }
    }
    Write-Host ("{0:HH:mm:ss} | Chamadas bem-sucedidas: {1} | Falhas: {2}" -f (Get-Date),$ok,$falhas)
    Start-Sleep -Seconds 120
}
