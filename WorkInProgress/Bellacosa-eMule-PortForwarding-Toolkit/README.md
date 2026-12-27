# Bellacosa eMule — Port Forwarding Toolkit

**Bellacosa Mainframe | Operação LowID | PowerShell para Windows**

Laboratório educacional para diagnosticar LowID no ED2K e restrições de firewall na rede Kad, em uma rede própria ou autorizada. Investiga o caminho entre os peers externos, o NAT do roteador, o Firewall do Windows e os sockets do eMule.

## Privacidade

Nenhum IP do ambiente original, MAC, credencial, IPv6, captura de tela ou saída real de diagnóstico está neste repositório. Os IPs privados e as portas abaixo são **exemplos fictícios** para a documentação; substitua-os pelos valores reais apenas na sua máquina. Não envie logs sem mascarar IPs, MACs e nomes de máquinas.

## Pré-requisitos

- Windows 10/11, Windows PowerShell 5.1.
- eMule instalado com portas TCP e UDP configuradas.
- Acesso autorizado ao roteador; PowerShell administrador para alterações de firewall.
- Abra o PowerShell na raiz deste projeto. Se scripts baixados forem bloqueados, revise-os primeiro e use, se apropriado, `Unblock-File -LiteralPath .\scripts\01-Rede.ps1` para cada arquivo confiável. Não desative proteções do sistema globalmente.

## 1. Identificar a rede

```powershell
.\scripts\01-Rede.ps1
```

Agrupa `ipconfig`, `Get-NetIPConfiguration`, `Get-NetConnectionProfile` e `arp -a`. Gateway padrão indica a próxima saída da rede, mas nem sempre é o modem da operadora. Um gateway digitado incorretamente pode causar ERR_CONNECTION_TIMED_OUT.

## 2. Testar o gateway

```powershell
.\scripts\02-TestarGateway.ps1
# Exemplo alternativo, IP fictício:
.\scripts\02-TestarGateway.ps1 -Gateway 192.168.50.1
```

Executa ping e Test-NetConnection nas portas TCP 80, 443, 8080 e 8443. Ping bloqueado não significa necessariamente equipamento desligado. A porta administrativa aberta não prova que o encaminhamento de portas funciona.

## 3. Conferir portas do eMule

Em Preferências > Conexão, anote as portas reais. Nos exemplos, TCP 4662 e UDP 4672 são números ilustrativos. O caminho do executável também deve ser conferido.

```powershell
.\scripts\03-CriarFirewall.ps1 -TcpPort 4662 -UdpPort 4672 -EmuleExe 'C:\Program Files\eMule\emule.exe' -WhatIf
```

Após revisar a prévia, execute novamente sem `-WhatIf` como administrador. As regras permitem tráfego de entrada somente no perfil Privado e para o executável selecionado. Não desabilitam o firewall. Se a rede for Pública, as regras não se aplicam. Não altere o perfil de uma rede não confiável.

## 4. Auditar regras e remover redundâncias

```powershell
.\scripts\04-AuditarFirewall.ps1
.\scripts\05-DesabilitarRegraAntiga.ps1 -RuleName 'NOME-EXATO-DA-REGRA' -WhatIf
```

A auditoria mostra portas, protocolo, programa, perfil e estado. Após revisar, retire `-WhatIf` apenas para desabilitar conscientemente uma regra obsoleta. Para reativá-la, use `Enable-NetFirewallRule -Name 'NOME-EXATO-DA-REGRA'` como administrador. Não delete regras desconhecidas.

## 5. Validar sockets

Com eMule aberto:

```powershell
.\scripts\06-TestarSockets.ps1 -TcpPort 4662 -UdpPort 4672
.\scripts\07-Netstat.ps1 -TcpPort 4662 -UdpPort 4672
```

TCP em Listen significa escuta local; UDP tem endpoint e não possui estado Listen. 0.0.0.0 representa associação a todas as interfaces IPv4 locais. Confira o PID e nome do processo; um socket ativo não garante alcance externo. O netstat fornece uma segunda visão.

## 6. Redirecionar portas no roteador

Exemplo de menu: Configurações > Rede Local > Redirecionar Portas. Os nomes variam conforme firmware.

| Campo | Regra TCP | Regra UDP |
|---|---|---|
| Nome | eMuleTCP | eMuleUDP |
| Protocolo | TCP | UDP |
| Porta externa | 4662 | 4672 |
| Porta interna | 4662 | 4672 |
| IP externo | Qualquer origem (conforme firmware) | Qualquer origem (conforme firmware) |
| IP interno (exemplo) | 192.168.50.20 | 192.168.50.20 |

Crie duas regras separadas. O IP externo é filtro de origem: consulte a interface/manual para representar qualquer origem; não presuma que 0.0.0.0 seja aceito. Reserve o endereço do PC pelo DHCP. Não ative DMZ, não desabilite firewall global, não altere WAN nem configure UPnP em paralelo desnecessariamente.

```mermaid
flowchart TD
    A[Peer externo] --> B[NAT do provedor, se existente]
    B --> C[Gateway doméstico - encaminhamento TCP/UDP]
    C --> D[Firewall Windows - regra específica]
    D --> E[eMule - sockets ativos]
```

## 7. Teste externo e CGNAT

Use Teste de portas do eMule; reconecte ED2K/Kad e confira seus estados. Um teste feito pelo próprio IP público dentro da LAN pode falhar sem NAT loopback. Não conclua que UDP está aberto usando apenas Test-NetConnection, que testa TCP.

```powershell
.\scripts\08-InvestigarCGNAT.ps1
.\scripts\08-InvestigarCGNAT.ps1 -ConsultarIPPublico -MostrarIP
```

A segunda chamada envia uma consulta HTTPS ao ipify e revela seu IP público localmente. Compare com WAN IPv4 do roteador, sem postar os valores. Faixas privadas (10/8, 172.16/12, 192.168/16) ou CGNAT (100.64/10) na WAN sinalizam NAT adicional. Traceroute apenas oferece pistas. NAT duplo pode requerer encaminhamento no equipamento anterior; CGNAT pode exigir IPv4 público da operadora.

## 8. Reverter as regras criadas pelo toolkit

```powershell
.\scripts\09-RemoverFirewallToolkit.ps1 -TcpPort 4662 -UdpPort 4672 -WhatIf
```

Após conferir, retire -WhatIf e confirme. Remova manualmente as duas regras correspondentes do roteador. O script não altera outras regras.

## Erros comuns

| Erro | Explicação / ação |
|---|---|
| ERR_CONNECTION_TIMED_OUT | Sem resposta do painel; confirme gateway e portas HTTP/HTTPS. |
| EmptyPipeElement | Pipe sem comando válido; cole a linha completa. |
| StreamAlreadyRedirected | Sintaxe de redirecionamento inválida; não copie os prompts PS> ou >>. |
| EnforcementStatus NotApplicable | Isoladamente não comprova falha; confira ActiveStore, perfil e teste real. |
| LowID apesar de Listen | Investigue regras, NAT, CGNAT, porta errada, IP DHCP alterado e teste externo. |

## Limitações e segurança

Os scripts são adaptações parametrizadas dos comandos do laboratório, não transcrições de dados pessoais; incluem auditoria e reversão. Não automatizam alterações no roteador, não garantem HighID, não fazem varredura da Internet e não incluem arquivos de terceiros. Execute apenas na sua própria rede ou com autorização. Use eMule para material que você tem direito de compartilhar.

Validação de execução no Windows deve ser realizada pelo usuário; este projeto não foi executado contra um roteador real.

**Bellacosa Mainframe — conhecimento compartilhado, café e tecnologia.**
