# Bellacosa Mainframe — AI Anomaly Forensic Toolkit

Laboratório educacional de análise de anomalias textuais, clipboard e colagem de comandos em Windows PowerShell 5.1. Desenvolvido a partir de uma investigação por Vagner Renato Bellacosa — Bellacosa Mainframe.

## O incidente

Uma resposta de IA apresentou uma sequência incomum com um prefixo BIND e muitos zeros separados por dois-pontos. Durante a coleta observamos também uma entrada de console aparentemente invertida e um clipboard contendo imagem, não texto. A investigação separa essas três ocorrências; não há prova de que compartilhem a mesma causa.

## Inventário

| Script | Objetivo |
|---|---|
| 01-Investigator-V1.ps1 | Versão histórica: lê clipboard, conta ocorrências e calcula SHA-256 |
| 02-Teste-Clipboard-Minimo.ps1 | Testa leitura de texto e versão PowerShell |
| 03-Investigator-V2.ps1 | Espera o usuário copiar texto; valida entrada e salva evidência |
| 04-Teste-Planetas.ps1 | Testa ordem de execução: Mercúrio a Netuno |
| 05-Diagnostico-PSReadLine.ps1 | Consulta módulo, opção e host; inclui comandos opcionais de teste |
| 06-Diagnostico-Clipboard-DotNet.ps1 | Identifica imagem, texto, arquivos, áudio e formatos via Windows Forms |
| 07-Analisar-Arquivo.ps1 | Analisa arquivo UTF-8 existente e calcula hash; valida caminho |
| 08-Investigator-V3-GUI.ps1 | Interface Windows Forms para colar, analisar, salvar e abrir as evidências |

Em examples/ há uma amostra sintética e o exemplo COBOL de PERFORM infinito (apenas para estudo). Não execute esse exemplo COBOL sem acrescentar uma condição de saída.

## Executar

Requer Windows PowerShell 5.1 e .NET Framework / Windows Forms. Abra o PowerShell ISE, carregue o script escolhido e pressione F5. Não são necessários privilégios administrativos. A execução em Windows precisa ser validada localmente.

### Fluxo recomendado: interface gráfica V3

1. Abra o script 08 no editor do ISE.
2. Pressione F5.
3. Copie a resposta problemática e cole dentro da janela.
4. Clique em ANALISAR E SALVAR.
5. Veja as métricas e clique em ABRIR EVIDENCIAS para localizar a cópia.

As versões V2 e V3 gravam localmente em %USERPROFILE%\BellacosaForense. A V1 grava no Desktop e é preservada para fins históricos: pode falhar quando o clipboard não contém texto.

### Processamento de arquivo

Salve a resposta no Bloco de Notas em UTF-8 ou use a amostra sintética:

```powershell
.\scripts\07-Analisar-Arquivo.ps1 -Arquivo .\examples\amostra-sintetica.txt
```

### Diagnóstico de clipboard

Execute 06 no ISE (STA). Copie texto, retorne ao ISE e só então pressione ENTER. Faça o print depois que o resultado aparecer. Print Screen e ferramentas de captura podem substituir o texto por imagem.

## Método e limites

- Contagem de ocorrências literais de :0, não de tokens internos da IA.
- Caracteres são unidades UTF-16; bytes UTF-8 podem divergir do tamanho da evidência em disco se houver BOM ou normalização de quebras de linha.
- Bloco repetitivo: dez ou mais ocorrências contíguas. O percentual informado não mede necessariamente corrupção.
- BIND seguido de dígitos não comprova existência de socket, porta ou vazamento de memória.
- SHA-256 permite verificar a integridade do arquivo salvo, mas não prova origem, autoria ou autenticidade prévia. A GUI registra o texto colado tal como disponibilizado pelo controle, não bytes da transmissão original.
- A ferramenta não acessa logs internos de serviços, não modifica registro, não envia dados e não comprova a causa do sintoma.
- Os scripts V1 a V3 preservam a evolução do laboratório, com pequenos ajustes de apresentação e robustez. O script 07 agora valida a existência do arquivo antes da leitura.
- Nenhuma evidência real, screenshot, conversa privada, credencial ou informação pessoal de diagnóstico é incluída.

## Testes

Consulte [roteiro de testes](docs/TESTES.md). Os resultados observados na conversa não equivalem a uma validação integral do código empacotado.

## Autor

Vagner Renato Bellacosa — Bellacosa Mainframe  
Blog: https://eljefemidnightlunch.blogspot.com/  
GitHub: https://github.com/VagnerBellacosa

Projeto educacional. Licença não definida; nenhuma licença de redistribuição foi presumida.
