# Bellacosa Mainframe · Memory War Room

Laboratório de memória virtual para Windows PowerShell 5.1. O objetivo é verificar se a redução da memória residente melhora a experiência de uso ou apenas muda os números do monitor. Não é um serviço de otimização automática.

## Início rápido

Extraia o ZIP, abra o Windows PowerShell na pasta que contém este README e execute um comando por vez. Comece sem privilégios administrativos. Revise o código e respeite a política de execução da máquina. Requer Windows com CIM/WMI e, para o último script, Chrome e permissão para usar Add-Type.

| Comando | O que observar |
|---|---|
| ` .\scripts\01-RAM.ps1 ` | Memória visível, disponível e ocupada |
| ` .\scripts\02-Top.ps1 -Top 25 ` | Processos ordenados por RAM residente, memória privada, handles e threads |
| ` .\scripts\03-Comparar.ps1 ` | Duas fotografias separadas por confirmação e espera de 3 s; mostra as 30 maiores reduções |
| ` .\scripts\04-Paginacao.ps1 ` | Comprometimento, cache, faltas de página e E/S |
| ` .\scripts\05-Pagefile.ps1 ` | Tamanho, uso e pico por arquivo de paginação em MB |
| ` .\scripts\06-Processo.ps1 -ProcessId 50832 ` | Nome, pai, criação e linha de comando; substitua o PID pelo atual |
| ` .\scripts\07-Monitor.ps1 -Controle ` | Coleta sem intervenção durante aproximadamente dois minutos |
| ` .\scripts\07-Monitor.ps1 ` | Mesma coleta com aviso para limpeza manual; não executa a limpeza |
| ` .\scripts\Limpar-RAM.ps1 ` | Experimento opcional: solicita redução do Working Set do Chrome da sessão atual |

## Protocolo de comparação

1. Salve o trabalho aberto. Desative temporariamente outros limpadores automáticos e mantenha a mesma carga de trabalho. Não deixe o script de limpeza rodando durante o controle.
2. Rode o monitor com `-Controle`. Aguarde 60 s, depois alterne as abas numa ordem definida. Registre eventuais travamentos.
3. Restabeleça condições iniciais semelhantes e rode sem `-Controle`. Aos 20 s, faça uma única limpeza manual pelo IObit. Anote a hora real: o aviso não confirma o clique. Aos 60 s repita a sequência de abas.
4. Compare os CSV em `resultados/` (UTF-8, separador `;`). Cada amostra inclui o tempo da coleta mais uma pausa de 2 s. Repita os pares de testes antes de concluir.

```powershell
$ultimo = Get-ChildItem .\resultados\*.csv | Sort-Object LastWriteTime -Descending | Select-Object -First 1
Import-Csv $ultimo.FullName -Delimiter ';' | Format-Table Segundos,Fase,Disponivel_MB,Chrome_MB,PagesInput_S,CPU_Percent
```

## Como interpretar

Working Set mede páginas residentes; Private Bytes mede memória privada comprometida, inclusive páginas não residentes. Não some os Working Sets para inferir RAM física liberada: páginas compartilhadas podem aparecer várias vezes. No comparador, valores negativos indicam crescimento. Processos sem data de início acessível ou ausentes em uma das fotos ficam de fora. A identificação combina PID e início para reduzir erros de reutilização de PID.

PageFaults_S inclui faltas leves. PagesInput_S conta páginas lidas para resolver faltas graves, não apenas leituras do pagefile. Compare também memória disponível, CPU e latência percebida. O monitor agrega processos por nome em todas as sessões; ChatGPT em uma aba aparece no navegador, não necessariamente em ChatGPT_MB. Os dados não identificam a API interna do IObit.

## Limpeza opcional e riscos

`Limpar-RAM.ps1` é o arquivo original. A primeira chamada ocorre imediatamente; o script espera 120 segundos após cada rodada. Pare com **Ctrl+C** na janela correspondente. Não inicia com o Windows. Não encerra o Chrome nem corrige vazamentos. Uma chamada bem-sucedida não garante ganho de desempenho. Pode aumentar faltas de página, leituras e demora ao alternar abas. Evite uso contínuo sem comparar resultados. Processos encerrados ou protegidos podem gerar falhas.

## Privacidade e validação

Não publique linhas de comando sem revisar tokens, caminhos e dados pessoais. CSV e logs são ignorados pelo Git. Versões 01–07 reorganizadas a partir do laboratório, com PID parametrizado e modo controle. Sem testes de execução no Windows nesta distribuição.

## Publicar no GitHub

Crie um repositório vazio chamado `Bellacosa-Memory-War-Room` na sua conta. Com Git instalado e autenticado, execute na raiz, substituindo SEU-USUARIO:

```powershell
git init -b main
git add README.md .gitignore scripts
git commit -m 'Laboratorio PowerShell de memoria virtual e paginacao'
git remote add origin https://github.com/SEU-USUARIO/Bellacosa-Memory-War-Room.git
git push -u origin main
```
