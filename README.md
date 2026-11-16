# Lost in Transmission

Simulador técnico 2D de diagnóstico de redes, desenvolvido em Godot 4 e GDScript.

Em `Lost in Transmission`, o jogador assume o papel de um engenheiro de comunicações responsável por restabelecer o enlace entre uma estação orbital e o controle terrestre. A missão combina investigação, configuração de equipamentos e testes de conectividade usando ferramentas inspiradas em comandos Linux reais.

> Projeto em desenvolvimento: MVP acadêmico com uma missão jogável.

## Visão geral

A estação perdeu a comunicação segura com o servidor terrestre. Para restaurá-la, o jogador precisa:

1. Corrigir a interferência no enlace de rádio.
2. Ajustar o endereço IP, a máscara e o gateway.
3. Ativar o serviço HTTPS.
4. Validar o certificado TLS.
5. Confirmar a comunicação com uma requisição final.

O jogo simula os protocolos e comandos internamente. Nenhum comando é executado no sistema operacional do jogador.

## Funcionalidades do MVP

- Interface fixa de console de operações.
- Monitor visual da topologia da rede.
- Configuração de frequência e modulação do rádio.
- Simulação simplificada de SNR, BER e interferência.
- Configuração de IPv4, máscara de sub-rede e gateway.
- Terminal de manutenção com histórico de comandos.
- Estado centralizado da rede por meio do autoload `NetworkState`.
- Simulação de ICMP, roteamento, TCP, HTTP, HTTPS e validação TLS.
- Tutorial contextual e dicas da missão.
- Resumo ao concluir a comunicação.

## Comandos disponíveis

```text
help
status
ping 10.0.0.1
ip addr
ip route
traceroute 10.0.0.10
curl https://ground-control.local
```

Os resultados dependem do estado atual da rede. Por exemplo, o `ping` pode falhar enquanto o enlace de rádio ou o gateway estiverem configurados incorretamente, mesmo que o serviço HTTPS esteja disponível.

## Requisitos

- Godot 4.x
- Git, para clonar o repositório
- Windows, Linux ou macOS
- Não há plugins, bibliotecas ou dependências externas

O projeto usa o renderer `gl_compatibility` e uma janela de referência de 1280 x 720 pixels.

## Instalação para desenvolvimento

### Windows

1. Baixe e instale o [Godot 4](https://godotengine.org/download/windows/) para Windows.
2. Instale o [Git for Windows](https://git-scm.com/download/win), caso ainda não esteja instalado.
3. Clone o repositório:

   ```powershell
   git clone https://github.com/leorohrba/Lost-in-Transmission
   cd "Lost in Transmission"
   ```

4. Abra o arquivo `project.godot` no Godot ou importe a pasta do projeto pelo Project Manager.
5. Pressione **F6** para executar a cena atual ou **F5** para executar a cena principal.

Para executar pelo PowerShell, a partir da pasta do projeto:

```powershell
godot.exe --path .
```

### Linux

1. Baixe a versão Linux do [Godot 4](https://godotengine.org/download/linux/) ou instale-a pelo gerenciador de pacotes da sua distribuição.
2. Instale o Git:

   ```bash
   sudo apt install git
   ```

   Em outras distribuições, use o gerenciador de pacotes correspondente.
3. Clone o repositório:

   ```bash
   git clone https://github.com/leorohrba/Lost-in-Transmission
   cd "Lost in Transmission"
   ```

4. Abra `project.godot` no Godot ou importe a pasta pelo Project Manager.
5. Pressione **F6** para executar a cena atual ou **F5** para executar a cena principal.

Para executar pelo terminal:

```bash
godot --path .
```

Se o executável tiver outro nome na sua instalação, use o caminho correspondente, por exemplo `godot4`.

### macOS

1. Baixe e instale o [Godot 4 para macOS](https://godotengine.org/download/macos/).
2. Instale o [Git](https://git-scm.com/download/mac), se necessário.
3. Clone o repositório:

   ```bash
   git clone https://github.com/leorohrba/Lost-in-Transmission
   cd "Lost in Transmission"
   ```

4. Abra o Godot, importe a pasta do projeto e abra `project.godot`.
5. Pressione **F6** para executar a cena atual ou **F5** para executar a cena principal.

Também é possível executar pelo terminal usando o binário incluído no aplicativo:

```bash
"/Applications/Godot.app/Contents/MacOS/Godot" --path .
```

## Executar os testes

O projeto possui um teste headless para validar a progressão completa da missão. Na raiz do projeto, execute:

```bash
godot --headless --path . --script tests/test_mission.gd
```

No Windows, use `godot.exe` no lugar de `godot` quando necessário.

A saída esperada é:

```text
Mission progression passed
```

## Exportar uma versão jogável

Para gerar uma versão distribuível:

1. Abra o projeto no Godot.
2. Acesse **Project > Export**.
3. Clique em **Add...** e escolha o alvo desejado: Windows, Linux ou macOS.
4. Se o Godot solicitar, instale os **Export Templates** da mesma versão do editor.
5. Escolha um nome e uma pasta de saída.
6. Clique em **Export Project**.

A versão exportada deve ser executada no mesmo sistema operacional para o qual foi criada. Para distribuir no GitHub, recomenda-se publicar os arquivos exportados em uma aba de **Releases**, mantendo o código-fonte neste repositório.

### Observações sobre exportação

- A exportação para macOS pode exigir assinatura e configuração adicional para distribuição fora da App Store.
- No Linux, torne o arquivo executável caso necessário:

  ```bash
  chmod +x "Lost in Transmission.x86_64"
  ```

- No Windows, distribua o executável junto com os arquivos e pastas gerados pelo Godot.
- Não há uma build pronta incluída neste repositório; ela deve ser gerada pelo menu de exportação do Godot ou por uma pipeline de CI.

## Estrutura do projeto

```text
.
├── GDD.md
├── project.godot
├── scenes/
│   └── main.tscn
├── scripts/
│   ├── main.gd
│   └── network_state.gd
└── tests/
    └── test_mission.gd
```

## Arquitetura

`NetworkState` é um autoload responsável pelo estado único da simulação. A interface consulta esse estado para atualizar o monitor, os equipamentos e o terminal, enquanto as ações do jogador alteram as configurações centralizadas da rede.

A lógica é deliberadamente simplificada: o jogo representa sintomas e resultados de diagnóstico sem implementar um stack TCP/IP, processamento real de sinais ou criptografia de produção.

## Roadmap

- Melhorar a apresentação visual dos equipamentos e da topologia.
- Expandir os testes de comandos do terminal.
- Adicionar mais detalhes ao resumo da missão.
- Criar builds automatizadas para as três plataformas.
- Preparar novas missões de diagnóstico.

## Licença

Este projeto ainda não possui uma licença definida. Consulte os responsáveis pelo projeto antes de reutilizar ou redistribuir o código e os materiais.
