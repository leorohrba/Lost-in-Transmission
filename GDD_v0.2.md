# LOST IN TRANSMISSION
## Game Design Document — MVP 0.2

**Autor:** Leonardo Rohrbacher  
**Versão:** 0.2  
**Plataforma:** PC  
**Engine:** Godot 4  
**Linguagem:** GDScript  
**Gênero:** Simulação técnica / Puzzle / Exploração  
**Perspectiva:** 2D Top-down  
**Modo:** Single-player  
**Escopo:** Uma missão jogável em um ambiente explorável  
**Objetivo de desenvolvimento:** Expandir o MVP 0.1 preservando os sistemas existentes e adicionando movimentação e interação com o ambiente.

---

# 1. Visão geral

LOST IN TRANSMISSION é um jogo de simulação técnica no qual o jogador assume o papel de um engenheiro responsável por recuperar a comunicação entre uma estação orbital e um servidor localizado na Terra.

Após uma série de falhas, a estação perdeu a capacidade de estabelecer uma conexão segura com seu centro de operações.

O jogador deverá investigar os problemas utilizando ferramentas inspiradas em equipamentos e comandos reais de redes e telecomunicações.

A versão 0.2 amplia a experiência original, introduzindo um ambiente 2D explorável que representa o interior da estação orbital.

O jogador poderá movimentar um personagem pelo ambiente, aproximar-se de equipamentos e interagir com terminais para acessar os sistemas técnicos já implementados.

A experiência combina:

- Exploração de um ambiente espacial.
- Interação com equipamentos.
- Diagnóstico técnico.
- Configuração de sistemas.
- Uso de terminal.
- Análise de informações e logs.
- Testes de conectividade.
- Resolução de problemas em sequência.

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

### 2.5. Exploração funcional

O ambiente explorável deve ter uma finalidade relacionada à experiência técnica.

O jogador deve percorrer o interior da nave para localizar equipamentos, acessar terminais e iniciar procedimentos de manutenção.

A exploração deve ser simples e funcional, sem transformar o jogo em um RPG ou jogo de aventura tradicional.

# 3. Premissa e narrativa

O jogador é um engenheiro de comunicações de uma estação orbital experimental.

Durante uma operação de rotina, a estação perde comunicação com o servidor terrestre.

O sistema de monitoramento apresenta três alertas:

1. Qualidade do sinal abaixo do limite operacional.
2. Falha de comunicação com o gateway terrestre.
3. Conexão segura com o servidor indisponível.

O jogador está dentro da estação e precisa acessar os equipamentos de manutenção para restabelecer a comunicação.

A narrativa permanece minimalista. O foco é a experiência técnica, não diálogos ou desenvolvimento de personagens.

# 4. Interface e experiência do usuário

A versão 0.2 combina duas interfaces:

1. Ambiente 2D explorável.
2. Interface técnica de simulação.

O ambiente explorável funciona como hub. A interface técnica existente continua responsável por apresentar equipamentos, terminal, monitoramento e configurações.

## 4.1. Ambiente explorável — Ship Interior

O interior da nave será representado por uma cena 2D com perspectiva top-down.

O jogador poderá movimentar o personagem em quatro direções:

- Cima.
- Baixo.
- Esquerda.
- Direita.

O cenário inicial será composto por uma única sala pequena, representando uma área de operações ou manutenção da estação.

O ambiente deverá conter:

- Piso.
- Paredes.
- Elementos estruturais.
- Equipamentos.
- Terminais.
- Elementos decorativos.

A composição visual será construída manualmente no editor do Godot utilizando o Tileset fornecido.

Não é necessário implementar uma nave completa ou múltiplos compartimentos nesta versão.

## 4.2. Direção visual

Utilizar os assets 2D selecionados para o projeto.

**Tileset:**

`A2_SciFi_Inside_Rasak.png`

Dimensões: 768 × 576 px.

O Tileset contém elementos de ambiente espacial, incluindo:

- Pisos.
- Painéis.
- Paredes.
- Janelas.
- Estruturas metálicas.
- Elementos de iluminação.
- Detalhes industriais.

A dimensão da célula-base ainda deverá ser confirmada durante a configuração do recurso TileSet.

O Tileset pode conter elementos que ocupam múltiplas células. Portanto, não assumir que todos os elementos possuem dimensões iguais.

**Personagem:**

`idle_walk.png`

Dimensões: 256 × 256 px.

Organização: 4 colunas × 4 linhas.

Dimensão individual dos frames: 64 × 64 px.

A sprite deverá ser utilizada por meio de SpriteFrames e AnimatedSprite2D, ou solução equivalente.

A organização dos frames deverá ser verificada antes da configuração das animações.

A versão inicial deve utilizar a animação de caminhada disponível. Não criar animações direcionais inexistentes.

## 4.3. Câmera

A câmera será fixa.

O cenário deverá ser dimensionado para que a sala inteira fique visível na área de jogo.

A câmera não acompanhará continuamente o personagem.

O jogador poderá movimentar-se livremente dentro dos limites físicos da sala, sem que o ambiente saia da área visível.

## 4.4. Interface de exploração

A interface de exploração deverá ser minimalista.

Elementos sugeridos:

- Indicador discreto do nome da área.
- Indicação contextual de interação.
- Mensagem como `Pressione E para interagir`.
- Eventual indicação do equipamento selecionado.

Evitar sobrecarregar a tela com elementos de interface.

## 4.5. Interface técnica

A interface técnica do MVP 0.1 deverá ser preservada.

Ela continua contendo:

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

O layout original deve permanecer funcional.

# 5. Loop principal

O ciclo de jogo da versão 0.2 será:

1. **EXPLORE:** movimentar-se pelo interior da nave.
2. **INTERACT:** aproximar-se de um terminal ou equipamento e interagir.
3. **DIAGNOSE:** executar comandos e analisar informações.
4. **CONFIGURE:** modificar os parâmetros necessários.
5. **TEST:** verificar se a alteração resolveu o problema.
6. **RESTORE:** confirmar a recuperação da comunicação.
7. **RETURN:** retornar ao ambiente explorável e prosseguir com a missão.

A exploração serve como meio de acesso aos sistemas técnicos.

O jogador não deve ser obrigado a repetir trajetos desnecessários.

# 6. Sistemas do jogo

## 6.1. Movimentação do personagem

O personagem será implementado utilizando `CharacterBody2D`.

Controles:

| Tecla | Ação |
|---|---|
| W | Movimentar para cima |
| A | Movimentar para esquerda |
| S | Movimentar para baixo |
| D | Movimentar para direita |
| Setas | Movimentação alternativa |
| E | Interagir com equipamento |
| Esc | Fechar interface ou retornar ao ambiente, quando aplicável |

Requisitos:

- Movimento em quatro direções.
- Velocidade configurável.
- Movimento responsivo.
- Colisão com paredes e obstáculos.
- Proibição de movimentação diagonal.
- Animação de caminhada quando disponível.
- Estado de repouso quando o personagem estiver parado.

A implementação deverá respeitar as limitações da sprite fornecida.

Caso a sprite tenha apenas uma orientação visual, utilizar uma solução simples e documentar a limitação. Não inventar frames de costas ou laterais.

## 6.2. Câmera e limites do ambiente

A câmera deverá utilizar uma configuração fixa.

A resolução e a escala da cena devem permitir visualizar toda a sala.

O personagem não poderá ultrapassar os limites do ambiente.

As colisões devem impedir a passagem através de:

- Paredes.
- Estruturas.
- Equipamentos sólidos.
- Outros obstáculos.

## 6.3. Sistema de interação

O jogador poderá interagir com equipamentos utilizando a tecla E.

O sistema deverá detectar quando o personagem estiver próximo de um objeto interativo.

Fluxo:

1. O personagem entra na área de interação.
2. O jogo identifica o objeto disponível.
3. A interface apresenta uma indicação de interação.
4. O jogador pressiona E.
5. O sistema executa a ação correspondente.

O sistema deverá ser reutilizável e preparado para suportar:

- Terminais.
- Computadores.
- Painéis de controle.
- Equipamentos de rádio.
- Portas.
- Outros objetos interativos.

No MVP 0.2, basta implementar a infraestrutura e pelo menos um terminal funcional.

## 6.4. Integração entre exploração e interface técnica

A interface técnica do MVP 0.1 será acessada por meio da interação com o terminal presente na sala.

Ao pressionar E próximo ao terminal:

- O ambiente de exploração será temporariamente ocultado ou desativado.
- A interface técnica existente será exibida.
- O jogador poderá executar diagnósticos e configurações.
- O estado da simulação permanecerá preservado.

Ao fechar a interface:

- O jogador retornará à cena de exploração.
- A posição do personagem será preservada.
- O estado da missão será mantido.
- As configurações realizadas continuarão aplicadas.

Não duplicar a lógica de simulação.

A integração deverá reutilizar o mesmo `NetworkState`, `NetworkSimulator` e `MissionManager` existentes.

## 6.5. Simulador central de rede

Este sistema permanece igual ao MVP 0.1.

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

## 6.6. Equipamento de rádio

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

## 6.7. Terminal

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

## 6.8. Configuração de rede

O jogador poderá configurar:

- Endereço IPv4.
- Máscara de sub-rede.
- Gateway padrão.

A implementação inicial deve suportar validação básica de endereços e sub-redes.

Não é necessário implementar um stack TCP/IP real.

## 6.9. Serviços e protocolos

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

A missão permanece igual à versão 0.1.

A diferença é que o jogador deverá acessar os sistemas técnicos por meio da exploração e interação com o terminal.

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
1. Acessar o terminal de manutenção.
2. Abrir o analisador ou painel de rádio.
3. Investigar a interferência.
4. Identificar uma frequência adequada.
5. Selecionar uma modulação compatível com a qualidade do sinal.
6. Testar novamente a comunicação.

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
- Tempo de conclusão, se disponível.
- Resultado final.

Não implementar ranking, pontuação complexa ou sistema de avaliação elaborado no MVP.

# 9. Arquitetura técnica

## 9.1. Engine

Godot 4 com GDScript.

Utilizar os recursos nativos da engine.

Para exploração:

- `Node2D`
- `TileMapLayer`
- `TileSet`
- `CharacterBody2D`
- `AnimatedSprite2D`
- `SpriteFrames`
- `CollisionShape2D`
- `Area2D`
- `Camera2D`
- `CanvasLayer`

A versão do Godot utilizada deverá ser verificada antes de escolher a estrutura definitiva.

## 9.2. Organização de cenas

Estrutura sugerida:

```text
lost_in_transmission/
├── project.godot
├── scenes/
│   ├── main.tscn
│   ├── ship_interior.tscn
│   ├── player.tscn
│   ├── interactables/
│   │   └── maintenance_terminal.tscn
│   ├── terminal.tscn
│   ├── network_monitor.tscn
│   └── equipment_panel.tscn
├── scripts/
│   ├── main.gd
│   ├── player.gd
│   ├── interactable.gd
│   ├── maintenance_terminal.gd
│   ├── network_state.gd
│   ├── network_simulator.gd
│   ├── terminal.gd
│   ├── mission_manager.gd
│   └── equipment_panel.gd
└── assets/
    ├── tilesets/
    │   └── A2_SciFi_Inside_Rasak.png
    ├── characters/
    │   └── idle_walk.png
    └── fonts/
```

Esta estrutura é uma referência. Antes de criar arquivos, verificar a organização real do projeto e reutilizar o que já existe.

## 9.3. Gerenciamento de cenas

A cena de exploração e a interface técnica devem funcionar como partes do mesmo jogo.

A integração deve permitir abrir e fechar a interface técnica sem perder:

- Posição do personagem.
- Estado do ambiente.
- Estado da rede.
- Progresso da missão.

Não criar uma segunda instância do estado central da rede.

## 9.4. Configuração do Tileset

O arquivo de Tileset possui dimensões de 768 × 576 px.

A dimensão da célula-base ainda não está confirmada.

Antes de configurar o Atlas Source:

1. Inspecionar as subdivisões visuais.
2. Verificar a documentação do asset, se disponível.
3. Identificar a grade-base.
4. Verificar se existem elementos que ocupam múltiplas células.
5. Configurar as colisões apropriadas.

A dimensão do frame do personagem não determina o tamanho do tile.

A configuração deverá permitir que o mapa seja editado manualmente no editor do Godot.

## 9.5. Configuração da sprite

O arquivo do personagem possui dimensões de 256 × 256 px.

A organização inicial é de 4 colunas e 4 linhas, com frames de 64 × 64 px.

Antes de configurar as animações:

1. Inspecionar os 16 frames.
2. Verificar a ordem dos frames.
3. Identificar o ciclo de caminhada.
4. Configurar a animação de caminhada.
5. Configurar o estado parado.
6. Verificar a compatibilidade visual com movimentação em quatro direções.

Não presumir que cada linha representa uma direção.

Se a sprite não oferecer animações direcionais, utilizar apenas as animações realmente disponíveis e documentar a limitação.

# 10. Escopo da versão 0.2

## Incluído

- Cena de interior da nave.
- Ambiente top-down.
- Uma sala pequena.
- Tileset configurado.
- Construção manual do cenário.
- Personagem controlável.
- Movimentação em quatro direções.
- Animação de caminhada disponível.
- Câmera fixa.
- Colisões.
- Limites do ambiente.
- Sistema de interação por proximidade.
- Tecla E para interagir.
- Pelo menos um terminal funcional.
- Abertura da interface técnica existente.
- Retorno ao ambiente preservando estado e posição.
- Missão original preservada.

## Fora do escopo

- Nave inteira.
- Múltiplos compartimentos.
- Campanha com várias missões.
- Sistema de contratos.
- NPCs.
- Diálogos complexos.
- Inventário.
- Combate.
- Física avançada.
- Plataforma e saltos.
- Movimentação com mouse.
- Câmera dinâmica.
- Animações complexas.
- Sistema de iluminação avançado.
- Processamento real de sinais.
- Stack TCP/IP real.
- Criptografia de produção.
- Sistema complexo de pontuação.

# 11. Critérios de conclusão do MVP 0.2

A expansão será considerada funcional quando:

1. O jogo iniciar corretamente.
2. A cena ShipInterior puder ser carregada.
3. O Tileset estiver configurado corretamente.
4. O cenário puder ser editado manualmente no Godot.
5. O personagem aparecer na posição inicial.
6. O personagem movimentar-se nas quatro direções.
7. O personagem respeitar as colisões.
8. A câmera permanecer fixa e mostrar toda a sala.
9. O jogador puder aproximar-se do terminal.
10. A indicação de interação aparecer corretamente.
11. A tecla E abrir a interface técnica existente.
12. O jogador conseguir executar as operações técnicas já implementadas.
13. O jogador conseguir retornar ao ambiente.
14. A posição do personagem for preservada.
15. O estado da rede e da missão permanecer intacto.
16. Os três incidentes da missão original continuarem funcionando.
17. A missão puder ser concluída normalmente.

**Prioridade absoluta:** preservar o MVP 0.1 e adicionar uma camada de exploração funcional, sem comprometer a simulação técnica original.
