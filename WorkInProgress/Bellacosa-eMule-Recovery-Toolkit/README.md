# ☕ Bellacosa eMule Recovery Toolkit — Operação Mula Fênix

**PowerShell | Recuperação de metadados | Auditoria | eMule | Windows**

Autor: Vagner Renato Bellacosa — [Bellacosa Mainframe](https://eljefemidnightlunch.blogspot.com/) · [GitHub](https://github.com/VagnerBellacosa)

Consolida a investigação original: 2.660 downloads auditados, 362 com PART e BAK presentes, mas MET ausente. São candidatos, não recuperações confirmadas. O projeto não contém dados reais dos downloads.

## Requisitos e segurança

Windows PowerShell 5.1. Feche normalmente o eMule antes de auditar ou restaurar. Confirme a pasta em Preferências > Diretórios. Faça e verifique backup completo da pasta Temp, de preferência em outro disco, antes de restaurar. Utilize apenas arquivos autorizados. Os diagnósticos não alteram o eMule; exportações são opcionais, e o restaurador simula por padrão. Não execute dois restauradores simultaneamente.

O caminho padrão usa `$env:USERPROFILE\Downloads\eMule\Temp`; substitua com `-Temp "D:\eMule\Temp"` quando necessário. Mantenha RecoveryTools.psm1 ao lado da pasta scripts. Revise todos os scripts antes de executar; se a política impedir a execução, consulte o administrador ou utilize uma política de sessão permitida em sua própria máquina.

## Catálogo
| Arquivo | Finalidade |
|---|---|
| [01-temp-auditor.ps1](scripts/01-temp-auditor.ps1) | Contagem PART/MET/BAK e tamanho lógico |
| [02-hash-extractor.ps1](scripts/02-hash-extractor.ps1) | Extração de hashes e CSV opcional |
| [03-met-inspector.ps1](scripts/03-met-inspector.ps1) | Inspeção de MET ou BAK individual |
| [04-orphan-detector.ps1](scripts/04-orphan-detector.ps1) | Classificação de PART e localização de metadados sem PART |
| [05-backup-comparator.ps1](scripts/05-backup-comparator.ps1) | Comparação de MET e BAK |
| [06-duplicate-hash-finder.ps1](scripts/06-duplicate-hash-finder.ps1) | Hashes duplicados entre PARTs distintos |
| [07-downloads-txt-parser.ps1](scripts/07-downloads-txt-parser.ps1) | Procura e extração de links locais em downloads.txt/bak |
| [08-recovery-planner.ps1](scripts/08-recovery-planner.ps1) | Planejamento de restauração, sem escrita nos downloads |
| [09-candidate-size.ps1](scripts/09-candidate-size.ps1) | Contagem e tamanho lógico de candidatos |
| [10-met-restorer.ps1](scripts/10-met-restorer.ps1) | Restauração seletiva com simulação, confirmação e sem sobrescrever |
| [11-recovery-report.ps1](scripts/11-recovery-report.ps1) | Relatório CSV e HTML local |
| [RecoveryTools.psm1](RecoveryTools.psm1) | Módulo auxiliar comum |

## Anatomia

O PART contém dados incompletos, MET mantém identidade/estado do download, BAK guarda uma versão anterior dos metadados. No layout tradicional: versão (offset 0, 1 byte), data (offset 1, 4 bytes), hash eD2K (offset 5, 16 bytes), quantidade de hashes de partes (offset 21, 2 bytes), hashset e tags. O leitor aceita formatos tradicionais 0xE0/0xE2 e verifica limites mínimos. Não interpreta formatos divididos (0xE1), tags completas nem compara blocos de dados. **Cabeçalho legível não garante integridade do MET ou correspondência de PART e BAK.** Tamanho lógico não significa bytes baixados.

## Passo a passo

Extraia o ZIP, entre na pasta do projeto e execute:

```powershell
.\scripts\01-temp-auditor.ps1
.\scripts\04-orphan-detector.ps1 -CsvPath .\inventario.csv
.\scripts\02-hash-extractor.ps1 -CsvPath .\hashes.csv
.\scripts\08-recovery-planner.ps1 -CsvPath .\plano.csv
.\scripts\09-candidate-size.ps1
.\scripts\11-recovery-report.ps1
```

O CSV e HTML não sobrescrevem relatórios existentes. Para inspecionar um backup, comparar metadados, procurar duplicidades ou links:

```powershell
.\scripts\03-met-inspector.ps1 -MetPath "$env:USERPROFILE\Downloads\eMule\Temp\001.part.met.bak"
.\scripts\05-backup-comparator.ps1
.\scripts\06-duplicate-hash-finder.ps1
.\scripts\07-downloads-txt-parser.ps1 -CsvPath .\links-locais.csv
```

Opcionalmente informe -Arquivos ao parser. Links são extraídos de registros locais, nunca abertos nem pesquisados automaticamente. Um hash sozinho não forma um link eD2K completo, que requer também nome e tamanho. Não exclua downloads com base em coincidência de hash.

## Restaurar com segurança

1. Feche o eMule normalmente e faça backup integral, verificando se a cópia pode ser lida.
2. Execute o plano e revise os registros. Um BAK antigo pode representar um estado anterior.
3. Simule cinco candidatos:

```powershell
.\scripts\10-met-restorer.ps1 -Limite 5
```

Opcionalmente selecione nomes específicos:

```powershell
.\scripts\10-met-restorer.ps1 -PartName '001.part','002.part' -Limite 2
```

4. Depois de verificar o backup, use a simulação WhatIf e, somente quando satisfeito, execute a restauração:

```powershell
.\scripts\10-met-restorer.ps1 -Limite 5 -Apply -BackupConfirmed -WhatIf
.\scripts\10-met-restorer.ps1 -Limite 5 -Apply -BackupConfirmed
```

O sinalizador BackupConfirmed é uma declaração do operador, não uma verificação automática do backup. A operação real pede confirmação, aceita somente backups com cabeçalho legível e limita cada lote a 50. Não sobrescreve MET, não apaga BAK e não modifica PART. MET existente porém corrompido exige avaliação manual. Ao abrir o eMule, verifique se os downloads reaparecem e os blocos são aceitos. Se algo falhar, pare e use o backup completo. Se funcionar, feche novamente o eMule e avance em lotes de 20 ou 50. Não restaure tudo de uma vez.

## Classificação

| Status | Significado |
|---|---|
| MET E BACKUP PRESENTES | Estrutura presente, não comprova integridade |
| SEM BACKUP | PART e MET presentes |
| CANDIDATO A RECUPERACAO | PART e BAK presentes, MET ausente |
| ORFAO | PART sem MET e BAK |
| CABECALHO LEGIVEL | Passou nas verificações superficiais |
| INDETERMINADO | Formato não suportado, ilegível ou truncado |

A restauração não garante que as fontes estejam disponíveis ou que o eMule aceite os metadados. Adicionar um link eD2K não reaproveita automaticamente um PART antigo.

## Privacidade

Não publique relatórios, hashes, links, nomes de arquivos ou arquivos temporários reais no GitHub. O .gitignore cobre extensões e pastas comuns de relatórios, mas confira sempre o git status antes do commit.

## Referências
- [eMule Project — downloads desaparecidos](https://www.emule-project.com/home/perl/help.cgi?l=1&rm=show_topic&topic_id=148)
- [eMule Project — arquivos temporários](https://www.emule-project.com/home/perl/help.cgi?l=1&rm=show_topic&topic_id=106)
- [aMule — formato dos metadados](https://amule-org.github.io/es/docs/developer/file-formats/part-met)
- [eMule Project — FAQ de downloads](https://www.emule-project.com/home/perl/help.cgi?l=1&rm=show_topic&topic_id=311)

## Validação e licença

v1.0 — estrutura do ZIP verificada. PowerShell não estava disponível no ambiente de criação; os scripts não foram executados no Windows. Teste primeiro em uma cópia com simulação. Licença a definir pelo autor.
