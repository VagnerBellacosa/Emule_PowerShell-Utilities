Add-Type -AssemblyName System.Windows.Forms
Write-Host "DIAGNOSTICO DO CLIPBOARD" -ForegroundColor Cyan
Read-Host "Copie alguma coisa e pressione ENTER" | Out-Null
$Clip = [System.Windows.Forms.Clipboard]
Write-Host "Contem texto   :" $Clip::ContainsText()
Write-Host "Contem imagem  :" $Clip::ContainsImage()
Write-Host "Contem arquivos:" $Clip::ContainsFileDropList()
Write-Host "Contem audio   :" $Clip::ContainsAudio()
$Dados = $Clip::GetDataObject()
if ($null -ne $Dados) {
    Write-Host "`nFORMATOS DISPONIVEIS" -ForegroundColor Yellow
    $Dados.GetFormats()
    if ($Clip::ContainsText()) {
        $Conteudo = $Clip::GetText()
        Write-Host "`nCaracteres:" $Conteudo.Length
        Write-Host "BIND:" ($Conteudo -match 'bind:\d+')
        Write-Host "Zeros:" ([regex]::Matches($Conteudo, ':0').Count)
    }
}
