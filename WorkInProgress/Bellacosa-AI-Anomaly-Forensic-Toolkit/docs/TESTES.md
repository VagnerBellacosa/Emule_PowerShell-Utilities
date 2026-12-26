# Roteiro de validação

| Caso | Resultado esperado |
|---|---|
| Teste dos planetas | 01 a 08 em ordem crescente |
| Clipboard texto | ContainsText True |
| Clipboard imagem | ContainsImage True; não há texto se a imagem for o único conteúdo |
| Arquivo inexistente | Script 07 apresenta um erro claro e não inicia análise |
| Amostra sintética | BIND bind:12345; 12 ocorrências de :0; SHA-256 do arquivo |
| GUI vazia | Mensagem de validação; nenhum arquivo salvo |
| GUI com amostra | 12 ocorrências; um bloco repetitivo; maior repetição 12 |
| GUI após análise | Cópia local e SHA-256; botão abre pasta |
| GUI limpar | Campos de entrada e relatório vazios |

## Evidência observada na investigação original

- Windows PowerShell 5.1: teste dos planetas no ISE em ordem correta.
- Clipboard .NET: imagem presente e texto ausente naquele teste.
- Arquivo de entrada inexistente: erro PathNotFound seguido de ArgumentNullException na versão antiga.
- A inversão visual do console e a origem do padrão textual permanecem sem causa comprovada.

Faça a comparação com Bloco de Notas, navegador e outra sessão; não inclua dados reais em commits públicos. Para repetir o teste, guarde o arquivo local antes de capturar a tela.
