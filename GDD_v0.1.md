# LOST IN TRANSMISSION
## Game Design Document — MVP 0.1

**Gênero:** Simulação técnica / Puzzle / Diagnóstico  
**Plataforma:** PC  
**Engine:** Godot 4  
**Linguagem:** GDScript  
**Perspectiva:** 2D, interface fixa  
**Modo:** Single-player  
**Escopo:** Uma missão jogável  
**Objetivo de desenvolvimento:** MVP funcional em poucos dias.

---

# 1. Visão geral

LOST IN TRANSMISSION é um jogo de simulação técnica no qual o jogador assume o papel de um engenheiro responsável por recuperar a comunicação entre uma estação orbital e um servidor localizado na Terra.

Após uma série de falhas, a estação perdeu a capacidade de estabelecer uma conexão segura com seu centro de operações.

O jogador deverá investigar os problemas utilizando ferramentas inspiradas em equipamentos e comandos reais de redes e telecomunicações.

A experiência combina:

- Diagnóstico técnico.
- Configuração de equipamentos.
- Uso de terminal.
- Análise de informações e logs.
- Testes de conectividade.
- Resolução de problemas em sequência.

O jogo deve transmitir a sensação de estar operando um sistema profissional, sem exigir conhecimento prévio avançado.

**Princípio central:** o jogador não deve simplesmente encontrar a resposta certa. Deve entender os sintomas, investigar a causa, aplicar uma correção e verificar se ela resolveu o problema.

# 2. Pilares de design

### 2.1. Autenticidade técnica

Os conceitos, comandos e equipamentos devem ser inspirados em tecnologias reais.

Exemplos:
- `ping`
- `ip addr`
- `ip route`
- `traceroute`
- `ss`
- `curl`
- `openssl`

As ferramentas serão simuladas internamente. Não executar comandos no sistema operacional do jogador.

### 2.2. Aprendizado por experimentação

O jogador aprende observando o resultado das próprias ações.

O jogo deve explicar conceitos quando necessário, mas evitar longos tutoriais ou textos acadêmicos.

### 2.3. Liberdade de investigação

Não mostrar imediatamente qual equipamento está quebrado ou qual configuração precisa ser alterada.

Apresentar sintomas e permitir que o jogador investigue usando as ferramentas disponíveis.

### 2.4. Feedback claro

Toda ação importante deve produzir feedback:

- Comando executado.
- Resultado do teste.
- Configuração alterada.
- Equipamento recuperado.
- Problema ainda existente.

# 3. Premissa e narrativa

O jogador é um engenheiro de comunicações de uma estação orbital experimental.

Durante uma operação de rotina, a estação perde comunicação com o servidor terrestre.

O sistema de monitoramento apresenta três alertas:

1. Qualidade do sinal abaixo do limite operacional.
2. Falha de comunicação com o gateway terrestre.
3. Conexão segura com o servidor indisponível.

O jogador recebe acesso ao console de manutenção e precisa restabelecer a comunicação.

A narrativa deve ser minimalista. O foco é a experiência técnica, não diálogos ou desenvolvimento de personagens.

# 4. Interface e experiência do usuário

A interface é fixa. Não existe movimentação de personagem.

A tela principal representa um console de operações dividido em áreas.

### 4.1. Layout principal

**Barra superior**
- Nome da missão.
- Estado geral da comunicação.
- Indicador de tempo ou duração da operação.
- Botão de ajuda.

**Painel lateral — Network Monitor**
- Representação simplificada da topologia.
- Estação orbital.
- Rádio/transceptor.
- Gateway.
- Servidor terrestre.
- Estado de cada conexão.

**Área central — Equipment Console**
- Equipamento selecionado.
- Informações técnicas.
- Configurações disponíveis.
- Botões e controles interativos.

**Área inferior — Terminal**
- Histórico de comandos.
- Campo para digitação.
- Saída dos comandos.
- Mensagens de erro e diagnóstico.

O layout pode utilizar abas para alternar entre equipamentos, monitor e informações da missão, caso seja necessário economizar espaço.

### 4.2. Direção visual

Estética de centro de operações técnicas:

- Fundo escuro.
- Painéis com aparência industrial e profissional.
- Tipografia monoespaçada para terminal e dados.
- Verde para operação normal.
- Amarelo para alerta.
- Vermelho para falha.
- Ciano ou azul para informações e conexões.

Evitar estética exageradamente futurista, efeitos visuais complexos ou animações que atrasem o desenvolvimento.

# 5. Loop principal

O ciclo de jogo é:

1. **OBSERVE:** identificar alertas e sintomas.
2. **DIAGNOSE:** executar comandos e analisar equipamentos.
3. **CONFIGURE:** modificar parâmetros necessários.
4. **TESTE:** verificar se a alteração resolveu o problema.
5. **RESTAURE:** confirmar a recuperação da comunicação.

O jogador pode repetir essas etapas livremente até resolver os incidentes.

Não deve existir uma sequência obrigatória de comandos. O jogador pode investigar da maneira que preferir.

# 6. Sistemas do jogo

## 6.1. Simulador central de rede

Este é o sistema mais importante do projeto.

Todos os painéis, equipamentos e comandos devem consultar e modificar um único estado interno da rede.

Exemplo:

- Alterar a frequência do rádio modifica a qualidade do enlace.
- A qualidade do enlace afeta a transmissão de pacotes.
- A configuração de IP e gateway afeta a conectividade.
- A conectividade permite ou impede o estabelecimento de TCP.
- A disponibilidade de TCP permite acessar o serviço HTTP/HTTPS.
- A validação TLS determina se a conexão segura pode ser estabelecida.

Não criar simulações independentes para cada painel.

Implementar uma lógica centralizada e simples, preparada para receber novos parâmetros futuramente.

## 6.2. Equipamento de rádio

O jogador poderá configurar:

- Frequência.
- Modulação.

Modulações disponíveis inicialmente:
- BPSK.
- QPSK.
- 16-QAM.

A simulação deve considerar:

- Interferência.
- Relação sinal-ruído (SNR).
- Taxa de erro de bits (BER), estimada de forma simplificada.

Não implementar processamento digital de sinais real.

Usar uma tabela de referência ou limiares para representar a relação entre SNR, modulação e qualidade da transmissão.

Conceito importante: modulações mais complexas transmitem mais bits por símbolo, mas exigem melhor qualidade de sinal.

## 6.3. Terminal

O terminal aceita comandos inspirados em ferramentas Linux reais.

Comandos obrigatórios do MVP:

| Comando | Função |
|---|---|
| `help` | Lista comandos disponíveis |
| `status` | Mostra o estado geral da rede |
| `ping` | Testa conectividade |
| `ip addr` | Exibe configuração IP |
| `ip route` | Exibe tabela de rotas |
| `traceroute` | Simula o caminho até o destino |
| `curl` | Testa acesso ao serviço HTTP/HTTPS |

Comandos adicionais, se houver tempo:
- `ss`
- `openssl`

Os comandos devem aceitar argumentos básicos, por exemplo:

`ping 10.0.0.1`

`curl https://ground-control.local`

`traceroute 10.0.0.10`

O terminal não precisa implementar toda a sintaxe das ferramentas reais. Deve aceitar apenas os formatos utilizados pelo jogo e apresentar resultados coerentes com o estado simulado.

Comandos inválidos devem produzir mensagens de erro compreensíveis.

## 6.4. Configuração de rede

O jogador poderá configurar:

- Endereço IPv4.
- Máscara de sub-rede.
- Gateway padrão.

A implementação inicial deve suportar validação básica de endereços e sub-redes.

Não é necessário implementar um stack TCP/IP real.

## 6.5. Serviços e protocolos

A simulação deverá representar:

**ICMP**
- Testes de conectividade via `ping`.
- Sucesso ou falha conforme a rota e o enlace.

**TCP**
- Estado da conexão.
- Porta de destino.
- Estabelecimento simplificado do handshake.

**UDP**
- Representação básica de comunicação sem conexão.
- Pode ser apresentado no painel de informações, sem precisar de um incidente próprio no MVP.

**HTTP**
- Requisição e resposta.
- Métodos básicos.
- Status codes.

**HTTPS/TLS**
- Conexão segura.
- Certificado.
- Validação de validade, hostname e autoridade certificadora.

Não implementar criptografia de produção nem um stack TLS real. A missão deve simular os estados e resultados de validação.

# 7. Missão do MVP — Restore Communications

A missão possui três incidentes principais.

## Incidente 1 — Radio Interference

**Situação:**

A estação orbital apresenta perda de pacotes e baixa qualidade de sinal.

**Sintomas:**
- SNR abaixo do esperado.
- BER elevado.
- Ping instável ou com perda de pacotes.

**Objetivo:**

Restabelecer um enlace de rádio confiável.

**Ações esperadas:**
1. Abrir o analisador ou painel de rádio.
2. Investigar a interferência.
3. Identificar uma frequência adequada.
4. Selecionar uma modulação compatível com a qualidade do sinal.
5. Testar novamente a comunicação.

**Conceitos apresentados:**
- Frequência.
- Interferência.
- SNR.
- BER.
- Modulação digital.

## Incidente 2 — Network Misconfiguration

**Situação:**

O enlace de rádio está funcionando, mas a estação não consegue alcançar corretamente o servidor terrestre.

**Sintomas:**
- Conexão física funcional.
- Configuração IP incorreta ou gateway inválido.
- Falha de comunicação com a rede de destino.

**Objetivo:**

Restabelecer a conectividade IP.

**Ações esperadas:**
1. Consultar `ip addr`.
2. Consultar `ip route`.
3. Identificar o erro de configuração.
4. Corrigir o endereço ou gateway.
5. Testar com `ping` e `traceroute`.

**Conceitos apresentados:**
- IPv4.
- Máscaras.
- Gateway.
- Roteamento.
- ICMP.

## Incidente 3 — Secure Connection Failure

**Situação:**

A estação consegue alcançar o servidor, mas não consegue estabelecer uma conexão HTTPS válida.

**Sintomas:**
- Ping funcionando.
- Servidor acessível por IP.
- Serviço HTTPS indisponível ou certificado inválido.

**Objetivo:**

Restabelecer uma conexão segura com o servidor terrestre.

**Ações esperadas:**
1. Verificar o serviço e a porta.
2. Testar a conexão TCP.
3. Fazer uma requisição HTTP/HTTPS.
4. Analisar o certificado.
5. Identificar e corrigir o problema de validação.
6. Confirmar a resposta HTTPS.

**Conceitos apresentados:**
- TCP.
- Portas.
- HTTP.
- HTTPS.
- TLS.
- Certificados digitais.

O jogo deve deixar claro que conseguir responder a um `ping` não significa que um serviço HTTP esteja funcionando.

# 8. Condições de vitória

A missão é concluída quando:

- O enlace de rádio apresenta qualidade suficiente.
- A estação consegue alcançar o gateway e o servidor.
- O serviço HTTPS está acessível.
- O certificado é validado corretamente.
- Uma requisição ao servidor retorna uma resposta de sucesso.

Ao concluir, apresentar:

**COMMUNICATION RESTORED**

Exibir também um resumo:

- Problemas identificados.
- Problemas corrigidos.
- Testes realizados.
- Tempo de conclusão.
- Resultado final.

Não implementar ranking, pontuação complexa ou sistema de avaliação elaborado no MVP.

# 9. Escopo técnico e arquitetura

## 9.1. Engine

Godot 4 com GDScript.

Interface construída com nós de UI do Godot, principalmente:

- `Control`
- `PanelContainer`
- `VBoxContainer`
- `HBoxContainer`
- `TabContainer`
- `RichTextLabel`
- `LineEdit`
- `Button`
- `Label`
- `ProgressBar`

Não é necessário criar movimentação, física ou sistemas de colisão.

## 9.2. Arquitetura inicial

Organizar o projeto em sistemas pequenos e independentes.

Estrutura sugerida:

```text
lost_in_transmission/
├── project.godot
├── scenes/
│   ├── main.tscn
│   ├── terminal.tscn
│   ├── network_monitor.tscn
│   └── equipment_panel.tscn
├── scripts/
│   ├── main.gd
│   ├── network_state.gd
│   ├── network_simulator.gd
│   ├── terminal.gd
│   ├── mission_manager.gd
│   └── equipment_panel.gd
└── assets/
    └── fonts/
```

O estado central da rede deve ser acessível aos demais sistemas.

Pode ser implementado como um Autoload/Singleton chamado `NetworkState`.

O simulador deve ser responsável por calcular os resultados das operações, evitando espalhar regras técnicas pela interface.

## 9.3. Preparação para expansão

Embora o MVP tenha poucas configurações, a estrutura deve permitir adicionar parâmetros posteriormente.

Por exemplo:

- Potência de transmissão.
- Largura de banda.
- MTU.
- Timeout.
- Portas adicionais.
- Cipher suites.
- Configurações avançadas de roteamento.

Evitar criar um sistema genérico excessivamente complexo. Basta manter os parâmetros organizados e separar interface, estado e lógica de simulação.

# 10. Fora do escopo do MVP

Não implementar agora:

- Campanha com múltiplas missões.
- Sistema de contratos.
- Progressão de carreira.
- Economia.
- Multiplayer.
- Movimentação de personagem.
- Física.
- Processamento real de sinais.
- Stack TCP/IP real.
- Criptografia de produção.
- Simulação completa de sistemas operacionais.
- Editor de mapas.
- Sistema complexo de pontuação.
- Árvore de habilidades.

Esses recursos poderão ser considerados após o MVP.

# 11. Critérios de conclusão do MVP

O MVP será considerado funcional quando:

1. O jogo abrir diretamente na interface principal.
2. O jogador conseguir visualizar os alertas da missão.
3. O painel de rádio permitir alterar frequência e modulação.
4. O terminal aceitar os comandos obrigatórios.
5. Os comandos retornarem resultados coerentes com o estado da rede.
6. O jogador conseguir corrigir a configuração IP.
7. O jogador conseguir resolver a falha HTTPS.
8. O monitor refletir as alterações realizadas.
9. A missão puder ser concluída sem intervenção externa.
10. O jogo apresentar a mensagem de comunicação restaurada.

**Prioridade absoluta:** ter uma missão completa e jogável, mesmo que visualmente simples.

---

