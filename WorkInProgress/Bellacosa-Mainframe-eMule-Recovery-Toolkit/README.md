# ☕ Bellacosa Mainframe — eMule Recovery Toolkit

**Operação Ressurreição da Mula** · PowerShell · NTFS · ED2K · Kademlia · Engenharia reversa de metadados

Um pequeno laboratório inspirado na filosofia de administração de sistemas mainframe: inventariar primeiro, preservar os dados existentes, recuperar informações por meio dos catálogos redundantes e reprocessar somente o que falta.

O projeto nasceu da investigação de uma fila de downloads com arquivos temporários ausentes, mas metadados sobreviventes. Seu objetivo é **auditoria e recuperação de referências de arquivos próprios ou autorizados**, sem baixar conteúdo da internet, remover arquivos existentes ou alterar configurações do eMule.

> **Atenção:** recriar um arquivo .part vazio não restaura fragmentos perdidos. O .part.met pode indicar que partes inexistentes já foram baixadas; o cliente pode rejeitar a entrada ou precisar reiniciar o download. Faça backup dos metadados e, se pretende recuperar bytes apagados, evite gravar na unidade afetada antes da recuperação. Não execute reparos no disco sem backup.

## 1. O que existe em um download

| Arquivo | Função |
|---|---|
| `001.part` | Dados parciais do download. |
| `001.part.met` | Metadados: hash, nome, tamanho, estado de partes. |
| `001.part.met.bak` | Cópia de segurança de metadados. |
| `downloads.txt` / `downloads.bak` | Lista de links da fila, quando existente. |
| `known.met` | Cache de nomes, tamanhos e hashes de arquivos conhecidos. |
| `known2_64.met` | Hashes AICH, não equivalente ao catálogo ED2K. |
| `cancelled.met` | Histórico/identificadores de downloads cancelados; não garante nome ou tamanho. |
| `*.emulecollection` | Coleções de referências; localizadas, mas não decodificadas neste toolkit. |

O hash ED2K tem 128 bits, representados por 32 caracteres hexadecimais. A identidade para um download convencional exige o hash e o tamanho exato em bytes. O nome pode ser descritivo, mas não deve ficar vazio no link.

```text
ed2k://|file|NOME|TAMANHO_EM_BYTES|HASH_DE_32_HEX|/
```

Um hash com formato correto não prova que o conteúdo exista na rede. Um hash isolado tampouco revela o tamanho por inversão matemática. O toolkit não emite links com tamanho zero ou nome vazio.

## 2. Requisitos

- Windows PowerShell 5.1 ou PowerShell 7 no Windows.
- Não exige instalar módulos externos.
- Diretório padrão: `%USERPROFILE%\Downloads\eMule\Temp`; todos os scripts de inventário aceitam caminho alternativo.
- Feche o eMule para recriar .part e, preferencialmente, leia cópias de metadados feitas com o cliente fechado.
- Os testes são sintéticos e não precisam de downloads reais. A compatibilidade com cada mod/versão do eMule precisa ser verificada.

## 3. Estrutura

| Script | O que faz | Efeito no diretório Temp |
|---|---|---|
| `scripts/01-Diagnosticar-Temp.ps1` | Inventaria os trios, atributos e ACL; opcionalmente testa gravação e diagnostica volume. | Somente leitura por padrão; `-TesteEscrita` cria um .tmp único. |
| `scripts/02-Extrair-ED2K.ps1` | Lê .part.met, .part.met.bak e arquivos known.met fornecidos; exporta links e pendências. | Somente leitura. |
| `scripts/03-Recriar-Part-Ausentes.ps1` | Simula ou cria .part ausentes, com CreateNew e até três tentativas; nunca sobrescreve um .part existente. | Somente leitura por padrão; `-Criar` cria placeholders de zero bytes. |
| `scripts/04-Localizar-Catalogos.ps1` | Busca catálogos em locais conhecidos; extrai links textuais da lista e do log. | Somente leitura. |
| `scripts/05-Consolidar-ED2K.ps1` | Cruza CSV por hash, deduplica, separa tamanhos conflitantes e pendências. | Somente leitura. |
| `scripts/Common.ps1` | Funções compartilhadas: enumeração, validação, leitor binário e criação de link. | Biblioteca; não executar isoladamente. |
| `tests/Test-Toolkit.ps1` | Testes de arquivos sintéticos, nomes escapados, tamanhos grandes, catálogo, simulação, preservação e consolidação. | Trabalha em pasta temporária própria. |

## 4. Uso rápido

Abra o PowerShell na pasta raiz do projeto. Caso o Windows bloqueie scripts por origem, use o parâmetro de execução apenas para essa chamada e somente após inspecionar o código. Não altere permanentemente as políticas de execução.

```powershell
$Temp = Join-Path $env:USERPROFILE 'Downloads\eMule\Temp'
# 1. Inventário sem escrever na pasta Temp
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\01-Diagnosticar-Temp.ps1 -Pasta $Temp

# 2. Extração dos metadados sobreviventes, inclusive .bak
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\02-Extrair-ED2K.ps1 -Pasta $Temp -Saida .\resultado-met

# 3. Simulação da criação de .part
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\03-Recriar-Part-Ausentes.ps1 -Pasta $Temp

# 4. Após backup e com eMule fechado: recriar apenas os ausentes
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\03-Recriar-Part-Ausentes.ps1 -Pasta $Temp -Criar -Saida .\resultado-recriacao

# 5. Descobrir catálogos e extrair links em texto
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\04-Localizar-Catalogos.ps1 -Saida .\resultado-texto
```

O diagnóstico só cria arquivos de relatório se `-Saida` for indicado. A extração e consolidação criam uma pasta de resultados em Downloads se `-Saida` não for informada. Use pastas novas para preservar relatórios antigos; nomes fixos de relatórios dentro de uma mesma pasta de saída podem ser substituídos. Para recuperação de arquivos apagados, prefira uma unidade física diferente para backups e relatórios.

### known.met: reconstruir e cruzar

Depois de localizar o catálogo real, faça uma cópia dele e informe seu caminho. Os comandos abaixo, executados no PowerShell, usam uma cópia de exemplo; ajuste o caminho.

```powershell
& .\scripts\02-Extrair-ED2K.ps1 -Pasta $Temp -KnownMet @('D:\Backup\known.met') -Saida .\resultado-met-com-known

& .\scripts\05-Consolidar-ED2K.ps1 -Csv @(
    '.\resultado-met-com-known\metadados.csv',
    '.\resultado-texto\metadados-texto.csv'
) -Saida .\resultado-unificado
```

Para procurar um hash específico, utilize `-Hash` com os 32 caracteres hexadecimais reais, sem publicar seus dados. A consolidação escolhe o primeiro nome válido quando vários registros compartilham hash e tamanho; tamanhos diferentes para o mesmo hash vão para revisão, sem gerar link automático. Um registro incompleto pode ser resolvido por outra fonte válida.

### Diagnóstico adicional do NTFS

```powershell
# Somente diagnóstico do volume — preferencialmente PowerShell como administrador.
fsutil dirty query C:
chkdsk C:
Get-PhysicalDisk | Format-Table FriendlyName, MediaType, HealthStatus, OperationalStatus, Size
Get-PSDrive C

# Consulta de eventos dos últimos 7 dias
Get-WinEvent -FilterHashtable @{LogName='System';StartTime=(Get-Date).AddDays(-7)} -ErrorAction SilentlyContinue |
  Where-Object ProviderName -match 'disk|ntfs|storahci|stornvme|volmgr' |
  Select-Object TimeCreated,Id,LevelDisplayName,Message
```

O teste de escrita opcional cria somente um arquivo de teste único, que fica no diretório para auditoria. Um CHKDSK limpo e um teste de escrita bem-sucedido são bons sinais, mas não excluem falhas intermitentes. Não use /F ou /R sem backup.

## 5. A arquitetura

```mermaid
flowchart TD
    A[Temp / Config / backups] --> B[Inventario dos trios]
    A --> C[Leitor binario MET]
    A --> D[Listas textuais ED2K]
    C --> E[Metadados + erros]
    D --> E
    E --> F[Consolidar por hash e tamanho]
    F --> G[Links validos]
    F --> H[Pendencias e conflitos]
    B --> I[Simulacao]
    I --> J[Opcional: criar PART vazio]
```

## 6. Como o leitor binário funciona

Layout padrão de .part.met E0/E2: versão, timestamp de quatro bytes, hash de 16 bytes, contador de hashes de partes, hashes de partes, número de tags e tags de tamanho variável. Para known.met 0E/0F, o cabeçalho contém a contagem de registros, seguida de registros de estrutura análoga. As tags 01 e 02 contêm nome e tamanho; inteiros de 64 bits são suportados. O leitor reconhece cabeçalhos e tags comuns, incluindo nomes compactos. Se encontrar um tipo desconhecido ou truncamento, registra erro; para known.met, interrompe naquele arquivo porque tentar adivinhar o próximo registro pode criar resultados falsos.

Limitações: E1 (split), variantes não documentadas, tags não reconhecidas (inclusive BSOB), coleções binárias e metadados corrompidos não são decodificados integralmente. O leitor não calcula o hash do conteúdo, não comprova disponibilidade na rede e não modifica os catálogos. Um resultado de 32 hex é um identificador observado, não prova de autenticidade.

## 7. Hash órfão: pesquisa e recuperação

- Procure a sequência hexadecimal no downloads.txt e downloads.bak (script 04), ou use o known.met (script 02).
- Cruze os CSV pelo hash (script 05).
- A pesquisa histórica `related::HASH` procura arquivos relacionados em servidores eD2K; depende do servidor e não é uma consulta exata garantida. Em modo Automático o eMule pode escolher Kad, que rejeita a sintaxe com dois-pontos. Não é automatizada aqui.
- Não tente fabricar o tamanho de um arquivo ou assumir que um magnet ED2K com apenas hash é suficiente.

## 8. Relatórios

| Arquivo | Descrição |
|---|---|
| inventario.csv | Estado nominal dos trios. |
| metadados.csv | Nome, tamanho, hash, origem, link, estado do parser. |
| pendencias-met.csv | Registros incompletos ou não interpretados. |
| links-met.txt | Links válidos dos metadados. |
| catalogos.csv | Localização dos arquivos de catálogo descobertos. |
| metadados-texto.csv / links-texto.txt | Registros e links das fontes textuais. |
| recriacao.csv | Resultado por .part, se solicitada a saída. |
| recuperados.csv / links-unificados.txt | Inventário final de referências válidas. |
| conflitos.csv / pendentes.csv | Inconsistências e hashes ainda sem recuperação. |

**Privacidade:** não publique resultados reais, nomes de arquivos privados, hashes da fila, logs, caminhos pessoais ou arquivos temporários. O .gitignore reduz inclusões acidentais, mas não é garantia; revise cada commit.

## 9. Testes

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tests\Test-Toolkit.ps1
```

O workflow em `.github/workflows/windows-tests.yml` valida no Windows PowerShell e PowerShell 7 quando executado pelo GitHub Actions. Os testes foram preparados com fixtures sintéticas; a primeira execução em Windows ainda deve ser feita e conferida.

## 10. Referências técnicas

- [eMule — arquivos utilizados](https://www.emule-project.com/home/perl/help.cgi?l=1&rm=show_topic&topic_id=106)
- [eMule — solução de problemas da fila](https://www.emule-project.com/home/perl/help.cgi?l=1&rm=show_topic&topic_id=311)
- [eMule — sintaxe de links](https://www.emule-project.com/home/perl/help.cgi?l=1&rm=show_topic&topic_id=422)
- [eMule — pesquisa de arquivos relacionados](https://www.emule-project.com/home/perl/help.cgi?l=17&rm=show_topic&topic_id=563)
- [aMule — formatos de arquivos](https://amule-org.github.io/docs/developer/file-formats)
- [aMule — formato part.met](https://amule-org.github.io/es/docs/developer/file-formats/part-met)
- [Microsoft — CHKDSK](https://learn.microsoft.com/pt-br/windows-server/administration/windows-commands/chkdsk)

## 11. Bellacosa Mainframe

Projeto educacional de Vagner Renato Bellacosa, voltado à recuperação de metadados e aos fundamentos de sistemas.

[Blog El Jefe Midnight Lunch](https://eljefemidnightlunch.blogspot.com/) · [GitHub VagnerBellacosa](https://github.com/VagnerBellacosa)

A pequena mula pode perder seus arquivos. O programador, entretanto, não deve perder a disciplina de auditar, registrar, preservar e verificar.
