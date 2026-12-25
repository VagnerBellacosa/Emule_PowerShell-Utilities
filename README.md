# ☕ Bellacosa Mainframe — eMule KAD Toolkit

**Operação Mula Desvendada | PowerShell | Windows | TCP/IP | Firewall | NAT | CGNAT**

Kit didático de investigação de conectividade P2P para o Padawan COBOL que acaba de descobrir que o Windows também possui uma espécie de PARMLIB para suas regras de rede.

**Autor:** Vagner Renato Bellacosa — [Bellacosa Mainframe](https://eljefemidnightlunch.blogspot.com/) · [GitHub](https://github.com/VagnerBellacosa)

## Objetivo

Investigar o estado *Kad sob firewall* e o Low ID do eMule, identificar portas realmente usadas pelo processo, configurar regras restritas e verificar os possíveis obstáculos entre o Windows e a internet. A abertura de portas pode melhorar a acessibilidade e a descoberta de fontes, mas não garante maior velocidade. Use somente em equipamentos e redes que você administra e para compartilhamento autorizado.

## Requisitos

- Windows 10 ou 11, Windows PowerShell 5.1 (ou PowerShell compatível com os módulos NetSecurity/NetTCPIP).
- eMule aberto durante a identificação e criação das regras.
- PowerShell elevado para alterações no firewall e no perfil de rede.
- Rede residencial confiável com perfil **Private**. Não mude o perfil de uma rede pública ou corporativa sem autorização.
- Acesso ao roteador, se for necessário configurar NAT.

## Catálogo de scripts

Todos os scripts são independentes. Execute somente os necessários.

| Script | Finalidade | Modifica o Windows? |
|---|---|---|
| [01-identificar-portas.ps1](scripts/01-identificar-portas.ps1) | Lista PID, executável, portas UDP e TCP em Listen. | Não |
| [02-liberar-kad-udp.ps1](scripts/02-liberar-kad-udp.ps1) | Libera uma porta UDP confirmada no processo. | Sim |
| [03-verificar-perfil-rede.ps1](scripts/03-verificar-perfil-rede.ps1) | Mostra o perfil de rede. | Não |
| [04-alterar-perfil-privado.ps1](scripts/04-alterar-perfil-privado.ps1) | Altera uma interface de confiança para Private. | Sim |
| [05-kad-firewall-booster.ps1](scripts/05-kad-firewall-booster.ps1) | Valida portas selecionadas no processo e cria regras individuais. | Sim |
| [06-auditar-regras.ps1](scripts/06-auditar-regras.ps1) | Lista regras Bellacosa e seus estados. | Não |
| [07-auditar-portas.ps1](scripts/07-auditar-portas.ps1) | Inspeciona protocolo, porta e executável associados. | Não |
| [08-reverter-regras.ps1](scripts/08-reverter-regras.ps1) | Remove apenas regras identificadas do toolkit. | Sim |
| [09-configuracao-ip.ps1](scripts/09-configuracao-ip.ps1) | Mostra IP local, gateway e DNS. | Não |
| [10-ip-publico.ps1](scripts/10-ip-publico.ps1) | Consulta o IP público no serviço ipify. | Não |
| [11-estatisticas-udp.ps1](scripts/11-estatisticas-udp.ps1) | Exibe contadores UDP do Windows via netstat. | Não |
| [12-monitor-udp.ps1](scripts/12-monitor-udp.ps1) | Atualiza os contadores a cada 10 segundos (padrão). | Não |
| [13-remover-regra-duplicada.ps1](scripts/13-remover-regra-duplicada.ps1) | Limpa a regra inicial duplicada quando a padronizada existe. | Sim |
| [14-descobrir-gateway.ps1](scripts/14-descobrir-gateway.ps1) | Obtém o endereço do gateway de uma interface. | Não |
| [15-investigar-cgnat.ps1](scripts/15-investigar-cgnat.ps1) | Mostra IPv4, gateway, rota e compara WAN com IP público quando informado. | Não |

## Laboratório passo a passo

### 1. Abra o PowerShell como administrador
Extraia o ZIP, entre na pasta extraída e ajuste o caminho abaixo conforme sua instalação.

```powershell
cd .\Bellacosa-eMule-KAD-Toolkit
.\scripts\01-identificar-portas.ps1
.\scripts\03-verificar-perfil-rede.ps1
```

Se a política local bloquear scripts, verifique a origem e o conteúdo dos arquivos. Em um computador próprio, use uma política apenas para a sessão, se permitido: `Set-ExecutionPolicy -Scope Process RemoteSigned`. Se arquivos obtidos da internet estiverem marcados como bloqueados, revise-os e desbloqueie somente os scripts confiáveis com `Unblock-File -LiteralPath .\scripts\01-identificar-portas.ps1`, repetindo para os necessários. Não contorne políticas administrativas.

### 2. Confirme as portas nas preferências do eMule

Exemplo do laboratório:

| Protocolo | Porta | Observação |
|---|---:|---|
| UDP | 61377 | Porta Kad observada |
| UDP | 61455 | Segunda porta UDP observada; confirmar finalidade antes de expor |
| TCP | 57423 | Porta em Listen |

As portas são exemplos: substitua pelas do seu próprio eMule. O script automático não abre indiscriminadamente todas as portas efêmeras detectadas.

### 3. Crie as regras necessárias

A opção `-WhatIf` simula as ações sem alterar o firewall. Para a porta Kad:

```powershell
.\scripts\02-liberar-kad-udp.ps1 -Porta 61377 -WhatIf
.\scripts\02-liberar-kad-udp.ps1 -Porta 61377
```

Ou utilize o Booster para UDP e TCP (dispensa executar o script 02):

```powershell
.\scripts\05-kad-firewall-booster.ps1 -UdpPort 61377 -TcpPort 57423 -WhatIf
.\scripts\05-kad-firewall-booster.ps1 -UdpPort 61377 -TcpPort 57423
```

Somente se a segunda UDP for confirmada como necessária:

```powershell
.\scripts\05-kad-firewall-booster.ps1 -UdpPort 61377,61455 -TcpPort 57423
```

O Booster cria regras de entrada limitadas ao executável, às portas selecionadas e ao perfil Private. Regras com o mesmo nome não são duplicadas nem sobrescritas; audite eventuais regras preexistentes. Não desativa o firewall, não muda o roteador e não modifica o eMule. Se houver bloqueio explícito ou firewall de terceiros, uma regra Allow isolada pode não ser suficiente.

Se você estiver em uma rede residencial confiável configurada incorretamente como Public, avalie:
```powershell
.\scripts\04-alterar-perfil-privado.ps1 -InterfaceAlias Ethernet -WhatIf
.\scripts\04-alterar-perfil-privado.ps1 -InterfaceAlias Ethernet
```
Confirme a alteração quando solicitado. Se precisar reverter o perfil, use `Set-NetConnectionProfile -InterfaceAlias Ethernet -NetworkCategory Public` quando esse tiver sido o perfil anterior.

### 4. Audite as regras e reconecte o Kad

```powershell
.\scripts\06-auditar-regras.ps1
.\scripts\07-auditar-portas.ps1
.\scripts\13-remover-regra-duplicada.ps1 -WhatIf
```

A limpeza de duplicidade é opcional e voltada a quem criou a regra manual original da conversa. Remova `-WhatIf` somente após conferir a listagem. Na aba Kad do eMule, desconecte e reconecte; aguarde a verificação da rede. Observe o estado Kad e o ID eD2K separadamente.

### 5. Investigue o roteador e CGNAT

```powershell
.\scripts\09-configuracao-ip.ps1
.\scripts\10-ip-publico.ps1
.\scripts\14-descobrir-gateway.ps1 -InterfaceAlias Ethernet
.\scripts\15-investigar-cgnat.ps1 -InterfaceAlias Ethernet
```

No painel administrativo do seu roteador, compare o IPv4 WAN (Internet) com o IPv4 público. Use o parâmetro `-WanIPv4` com o valor real exibido no equipamento. O diagnóstico por traceroute sozinho não comprova CGNAT.

| Encontrado na WAN | Interpretação |
|---|---|
| 100.64.0.0/10 | Forte indício de endereço compartilhado (CGNAT) |
| 10.0.0.0/8, 172.16.0.0/12 ou 192.168.0.0/16 | NAT adicional, não necessariamente CGNAT |
| WAN igual ao IP público | CGNAT IPv4 improvável, mas não prova que as portas estão acessíveis |

Se necessário, em seu próprio roteador, encaminhe as portas TCP/UDP realmente configuradas no eMule para o IPv4 LAN atual do computador. Reserve o endereço no DHCP para evitar mudança futura. Não use DMZ nem exponha todas as portas. Se a operadora usar CGNAT, consulte-a sobre opções de IPv4 público. O kit não altera o roteador automaticamente.

**Privacidade:** os scripts 10 e 15 consultam ipify, que recebe o IP público. Use `-SemConsultaExterna` no script 15 para omitir essa consulta; o traceroute continua enviando sondas a 1.1.1.1. Não publique IPs reais, credenciais nem capturas de painéis do roteador no GitHub.

### 6. Monitore o UDP

```powershell
.\scripts\11-estatisticas-udp.ps1
.\scripts\12-monitor-udp.ps1 -Intervalo 10
```

Pressione Ctrl+C para sair do monitor. Os números são acumulados e globais no Windows; não equivalem à taxa de perda específica de Kad. `Test-NetConnection -Port` testa TCP e não confirma abertura UDP.

### 7. Reverta as mudanças quando necessário

```powershell
.\scripts\08-reverter-regras.ps1 -WhatIf
.\scripts\08-reverter-regras.ps1
```

A remoção solicita confirmação. O script não desfaz alterações manuais no roteador nem no perfil da rede.

## Desempenho: ponto de partida experimental

- Limite de conexões: 500; fontes por arquivo: 500.
- Novas conexões a cada 5 segundos: 20.
- Limite de upload: 70–80% da capacidade efetivamente medida.
- Manter portas estáveis, Kad e eD2K habilitadas.
- Ajustar progressivamente de acordo com os resultados; reduzir conexões se o roteador ficar instável.

Nenhuma regra garante High ID, Kad aberta ou maior velocidade; disponibilidade das fontes, NAT, firewall externo e capacidade do equipamento também influenciam.

## Referências

- [Microsoft Learn — New-NetFirewallRule](https://learn.microsoft.com/powershell/module/netsecurity/new-netfirewallrule)
- [Microsoft Learn — gerenciamento do Firewall Windows por linha de comando](https://learn.microsoft.com/en-us/windows/security/operating-system-security/network-security/windows-firewall/configure-with-command-line)
- [aMule Project — FAQ de firewall e NAT](https://wiki.amule.org/t/index.php?title=Firewall)
- [RFC 6598 — Shared Address Space](https://www.rfc-editor.org/rfc/rfc6598)

## Notas de versão e validação

v1.0: consolidação dos comandos da investigação original em 15 scripts autônomos, com parâmetros, simulação e confirmação nas operações sensíveis. O projeto foi revisado estruturalmente; os comandos originais foram usados no laboratório relatado, mas os novos arquivos não foram executados nesta máquina Windows. Teste primeiro com -WhatIf. Não há licença declarada; o autor pode selecionar uma ao publicar o repositório.
