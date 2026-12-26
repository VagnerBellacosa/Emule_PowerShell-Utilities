# BELLACOSA MAINFRAME - CHATGPT ANOMALY INVESTIGATOR V3
# Windows PowerShell 5.1 (STA / ISE)
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$Form = New-Object System.Windows.Forms.Form
$Form.Text = "Bellacosa Mainframe - Anomaly Investigator V3"
$Form.ClientSize = New-Object System.Drawing.Size(835,610)
$Form.StartPosition = "CenterScreen"
$Form.BackColor = "#102030"
$Form.FormBorderStyle = 'FixedDialog'
$Form.MaximizeBox = $false

$Titulo = New-Object System.Windows.Forms.Label
$Titulo.Text = "BELLACOSA MAINFRAME - ANOMALY INVESTIGATOR"
$Titulo.Location = New-Object System.Drawing.Point(15,15)
$Titulo.Size = New-Object System.Drawing.Size(800,30)
$Titulo.ForeColor = "Cyan"
$Titulo.Font = New-Object System.Drawing.Font("Consolas",15)
$Form.Controls.Add($Titulo)

$Instrucao = New-Object System.Windows.Forms.Label
$Instrucao.Text = "Cole o texto defeituoso abaixo usando CTRL+V"
$Instrucao.Location = New-Object System.Drawing.Point(15,50)
$Instrucao.Size = New-Object System.Drawing.Size(800,25)
$Instrucao.ForeColor = "Yellow"
$Form.Controls.Add($Instrucao)

$Entrada = New-Object System.Windows.Forms.TextBox
$Entrada.Multiline = $true
$Entrada.ScrollBars = "Both"
$Entrada.WordWrap = $false
$Entrada.MaxLength = 0
$Entrada.Location = New-Object System.Drawing.Point(15,80)
$Entrada.Size = New-Object System.Drawing.Size(800,250)
$Entrada.Font = New-Object System.Drawing.Font("Consolas",11)
$Entrada.BackColor = "Black"
$Entrada.ForeColor = "Lime"
$Form.Controls.Add($Entrada)

$Resultado = New-Object System.Windows.Forms.TextBox
$Resultado.Multiline = $true
$Resultado.ReadOnly = $true
$Resultado.ScrollBars = "Both"
$Resultado.WordWrap = $false
$Resultado.Location = New-Object System.Drawing.Point(15,390)
$Resultado.Size = New-Object System.Drawing.Size(800,200)
$Resultado.BackColor = "Black"
$Resultado.ForeColor = "Cyan"
$Resultado.Font = New-Object System.Drawing.Font("Consolas",11)
$Form.Controls.Add($Resultado)

$Analisar = New-Object System.Windows.Forms.Button
$Analisar.Text = "ANALISAR E SALVAR"
$Analisar.Location = New-Object System.Drawing.Point(15,340)
$Analisar.Size = New-Object System.Drawing.Size(200,40)
$Analisar.BackColor = "LightGreen"
$Form.Controls.Add($Analisar)

$Analisar.Add_Click({
    try {
        $Texto = $Entrada.Text
        if ([string]::IsNullOrWhiteSpace($Texto)) {
            [void][System.Windows.Forms.MessageBox]::Show("Nenhum texto informado!")
            return
        }
        $Total = $Texto.Length
        $Bytes = [Text.Encoding]::UTF8.GetByteCount($Texto)
        $Bind = [regex]::Match($Texto, 'bind:\d+').Value
        $Zeros = [regex]::Matches($Texto, ':0').Count
        $Blocos = [regex]::Matches($Texto, '(?::0){10,}')
        $Maior = 0
        foreach ($Bloco in $Blocos) {
            $Quantidade = $Bloco.Length / 2
            if ($Quantidade -gt $Maior) { $Maior = $Quantidade }
        }
        $Percentual = [math]::Round(($Zeros * 2.0 / $Total) * 100, 4)
        $Pasta = Join-Path $env:USERPROFILE "BellacosaForense"
        New-Item -Path $Pasta -ItemType Directory -Force -ErrorAction Stop | Out-Null
        $Data = Get-Date -Format "yyyyMMdd_HHmmss_fff"
        $Arquivo = Join-Path $Pasta "Anomalia_$Data.txt"
        $UTF8 = New-Object System.Text.UTF8Encoding($false)
        [IO.File]::WriteAllText($Arquivo, $Texto, $UTF8)
        $Hash = (Get-FileHash -Path $Arquivo -Algorithm SHA256 -ErrorAction Stop).Hash
        $Resultado.Text = @"
RELATORIO DE INVESTIGACAO
==========================================
Caracteres UTF16   : $Total
Bytes UTF8         : $Bytes
BIND encontrado    : $Bind
Total de :0        : $Zeros
Blocos repetitivos : $($Blocos.Count)
Maior repeticao    : $Maior
Percentual de :0   : $Percentual %
Arquivo            : $Arquivo
SHA256             : $Hash
"@
    } catch { $Resultado.Text = $_.Exception.Message }
})

$Limpar = New-Object System.Windows.Forms.Button
$Limpar.Text = "LIMPAR"
$Limpar.Location = New-Object System.Drawing.Point(230,340)
$Limpar.Size = New-Object System.Drawing.Size(150,40)
$Limpar.BackColor = "LightYellow"
$Limpar.Add_Click({
    $Entrada.Clear()
    $Resultado.Clear()
    $Entrada.Focus()
})
$Form.Controls.Add($Limpar)

$Abrir = New-Object System.Windows.Forms.Button
$Abrir.Text = "ABRIR EVIDENCIAS"
$Abrir.Location = New-Object System.Drawing.Point(395,340)
$Abrir.Size = New-Object System.Drawing.Size(200,40)
$Abrir.BackColor = "LightBlue"
$Abrir.Add_Click({
    $Pasta = Join-Path $env:USERPROFILE "BellacosaForense"
    if (Test-Path -LiteralPath $Pasta) {
        Invoke-Item -LiteralPath $Pasta
    } else {
        [void][System.Windows.Forms.MessageBox]::Show("Nenhuma evidencia salva ainda.")
    }
})
$Form.Controls.Add($Abrir)
$Form.Add_Shown({ $Entrada.Focus() })
try { [void]$Form.ShowDialog() } finally { $Form.Dispose() }
