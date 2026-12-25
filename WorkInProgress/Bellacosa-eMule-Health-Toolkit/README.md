# ☕ Bellacosa Mainframe — eMule Health Toolkit

**Operação Mula Saudável | Diagnóstico e auditoria | Windows PowerShell 5.1**

Autor: Vagner Renato Bellacosa — [Bellacosa Mainframe](https://eljefemidnightlunch.blogspot.com/) · [GitHub](https://github.com/VagnerBellacosa)

Este kit complementa o eMule KAD Toolkit. Seu objetivo é investigar estabilidade, recursos, funcionamento, permissões e conectividade local sem alterar regras, arquivos de configuração, ACLs, serviços ou registros. Apenas o script 10 grava um relatório solicitado. As sondas externas do script 09 são opcionais; a validação de assinatura pode consultar serviços de certificados conforme a política do Windows.

## Requisitos

Windows 10/11, Windows PowerShell 5.1 e módulos nativos NetTCPIP, NetSecurity, CIM. Abra o eMule para auditar o processo ativo. Use PowerShell como administrador quando necessário para ler firewall, endpoints e eventos; isso não significa que o eMule deva executar elevado. Algumas consultas podem ficar indisponíveis conforme versão ou política.

## Catálogo

| Script | Finalidade | Evidência |
|---|---|---|
| [01-processo-integridade.ps1](scripts/01-processo-integridade.ps1) | Processo e executável | PID, proprietário, resposta da janela, versão, SHA-256 e assinatura |
| [02-recursos-processo.ps1](scripts/02-recursos-processo.ps1) | Uso de recursos | CPU normalizada por CPU lógica, RAM, memória privada, handles, threads |
| [03-conexoes-tcp-udp.ps1](scripts/03-conexoes-tcp-udp.ps1) | Rede do processo | Estados TCP, portas em Listen e endpoints UDP |
| [04-firewall-permissoes-rede.ps1](scripts/04-firewall-permissoes-rede.ps1) | Firewall ativo | Perfis, ações padrão e regras candidatas por executável; genéricas opcionais |
| [05-permissoes-arquivos.ps1](scripts/05-permissoes-arquivos.ps1) | Permissões NTFS | Identidade da sessão, elevação, proprietário e ACLs |
| [06-configuracao-emule.ps1](scripts/06-configuracao-emule.ps1) | Preferências | Parâmetros numéricos/booleanos selecionados, sem credenciais |
| [07-disco-e-fila-temporaria.ps1](scripts/07-disco-e-fila-temporaria.ps1) | Disco e diretórios | Espaço livre e agregados .part/.part.met/.bak, sem listar títulos |
| [08-eventos-falhas.ps1](scripts/08-eventos-falhas.ps1) | Estabilidade | Eventos de aplicação e WER relacionados ao emule.exe |
| [09-rede-e-protecao.ps1](scripts/09-rede-e-protecao.ps1) | Ambiente de rede | Adaptadores, erros, UDP e provedores de proteção registrados |
| [10-relatorio-saude.ps1](scripts/10-relatorio-saude.ps1) | Relatório consolidado | Executa os nove diagnósticos e grava TXT local |

## Como usar

Extraia a pasta, abra PowerShell e navegue para ela. Confira os scripts antes de executar; se a política bloquear a execução, consulte o administrador ou, em máquina própria, avalie `Set-ExecutionPolicy -Scope Process RemoteSigned` somente para a sessão atual. Não desative proteções.

### Checklist inicial

```powershell
.\scripts\01-processo-integridade.ps1
.\scripts\02-recursos-processo.ps1 -Intervalo 5 -Amostras 10
.\scripts\03-conexoes-tcp-udp.ps1
.\scripts\04-firewall-permissoes-rede.ps1 -IncluirGenericas
.\scripts\05-permissoes-arquivos.ps1
```

O monitor CPU mede o consumo entre amostras, normalizado pelo número de processadores lógicos visíveis. No firewall, regras genéricas podem ser numerosas; a listagem é uma investigação preliminar, não um simulador completo da Windows Filtering Platform. Portas especiais, serviços, regras de bloqueio e condições adicionais precisam de análise.

### Configuração, disco e permissões

Confira os caminhos reais em Preferências > Diretórios do eMule. Os caminhos abaixo são exemplos, não uma suposição sobre a instalação.

```powershell
.\scripts\06-configuracao-emule.ps1
.\scripts\06-configuracao-emule.ps1 -PreferencesIni "D:\eMule\config\preferences.ini"
.\scripts\05-permissoes-arquivos.ps1 -Pastas "D:\eMule\Temp","D:\eMule\Incoming"
.\scripts\07-disco-e-fila-temporaria.ps1 -TempDir "D:\eMule\Temp" -IncomingDir "D:\eMule\Incoming"
```

A leitura de `preferences.ini` é seletiva: não imprime senhas, hashes de usuário ou valores de chaves não reconhecidas. A descoberta automática procura apenas caminhos comuns e pede indicação explícita quando há ambiguidade. A ausência de uma pasta ou chave não prova defeito.

O script 05 não cria arquivos de teste nem modifica permissões; ACLs não determinam sozinhas o acesso efetivo (grupos, privilégios, herança, UAC e token do processo). Evite conceder controle total a Todos ou executar o eMule como administrador como solução genérica.

### Falhas e ambiente

```powershell
.\scripts\08-eventos-falhas.ps1 -Dias 14 -Limite 40
.\scripts\09-rede-e-protecao.ps1
.\scripts\09-rede-e-protecao.ps1 -TestarConectividade
```

O último comando faz sondas externas. O inventário de provedores depende do Windows Security Center; não comprova que AVG, Defender ou outro produto está efetivamente protegendo ou bloqueando o aplicativo. Não desative antivírus nem firewall. O script 08 procura ocorrências de emule.exe nos eventos 1000/1001/1002 (incluindo WER); o texto integral pode conter dados pessoais.

### Relatório consolidado

```powershell
.\scripts\10-relatorio-saude.ps1
```

Com caminhos personalizados:

```powershell
.\scripts\10-relatorio-saude.ps1 -TempDir "D:\eMule\Temp" -IncomingDir "D:\eMule\Incoming" -PreferencesIni "D:\eMule\config\preferences.ini" -OutputPath ".\saude-emule.txt"
```

O script 10 depende dos outros nove na mesma pasta. Ele coleta evidências, registra se uma seção falhar, e não sobrescreve um relatório existente. Por padrão o arquivo recebe data e hora; veja a mensagem final. Se o eMule estiver fechado, algumas seções registrarão erro; execute novamente com o processo aberto. Nenhuma sonda externa opcional é habilitada pelo relatório.

## Como interpretar

| Indicador | O que investigar |
|---|---|
| Processo ausente ou não respondendo | Eventos de falha, recursos e configuração; resposta da janela não avalia todos os componentes |
| CPU ou memória crescendo continuamente | Compare várias amostras sob carga semelhante; confirme se há atividade legítima |
| TCP sem Listen ou UDP ausente | Confirme as portas nas Preferências e se a rede correspondente está ativa |
| Regra de bloqueio ou perfil incompatível | Inspecione regras efetivas e software de segurança; não desative o firewall |
| Pouco espaço de armazenamento | Libere espaço de forma segura; não apague arquivos .part automaticamente |
| Falhas recorrentes 1000/1001/1002 | Compare horários, versão, módulo de falha e ação anterior |
| Erros e descartes de rede aumentando | Compare amostras; contadores são globais e não equivalem à perda Kad |
| SHA-256 não reconhecido ou assinatura ausente | Compare com uma fonte oficial confiável quando disponível; ausência de assinatura não implica malware |

**Kad:** o eMule continua sendo a fonte para seu estado Kad, Low/High ID, fontes e taxas reais de transferências. A existência de portas locais, de regras Allow ou de TCP estabelecido não comprova acesso UDP externo. Use o kit KAD para NAT/CGNAT e verificação da conectividade externa. Não há classificação artificial de saúde nem diagnóstico conclusivo com um único contador.

## Privacidade e segurança

Os relatórios podem incluir nomes de contas, caminhos, IPs, hashes e eventos. Revise e anonimize antes de publicar no GitHub. A opção `-Detalhes` do script 03 inclui IPs remotos; por padrão não os exibe. Não copie arquivos de preferências integralmente para repositórios. Use o kit apenas em equipamentos autorizados e para compartilhamento legítimo.

## Publicação e validação

O ZIP contém a pasta pronta para GitHub, sem dados coletados do computador do autor. Os arquivos foram revisados estruturalmente, mas não executados no Windows nesta sessão. Teste em seu próprio ambiente. Licença a escolher pelo autor antes de publicar.
