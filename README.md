# Godot Cloud Visual Lab — edição otimizada para Claude

**Autor e mantenedor:** `_lybyd0`  
**Escopo:** automação de execução, validação e inspeção visual de projetos Godot 4 em sandbox Linux remoto.

Godot Cloud Visual Lab é um conjunto de scripts de engenharia de ferramentas e uma Skill de operação. Seu foco é reduzir a variabilidade do ciclo de QA: localizar ou provisionar uma versão conhecida da engine, importar o projeto, rodar verificações headless, capturar evidências via Xvfb/Mesa e permitir retestes direcionados após mudanças. A camada de automação é independente do código de gameplay do projeto testado.

## Arquitetura do fluxo

```mermaid
flowchart TD
    A[Projeto Godot] --> B[Localização do executável em cache]
    B -->|Ausente| C[Provisionamento de versão fixada]
    B --> D[Importação e validação]
    C --> D
    D --> E[Testes headless e testes do projeto]
    E --> F[Captura visual via Xvfb e Mesa]
    F --> G[Inspeção dos PNGs e métricas]
    G --> H[Relatório e reteste focado]
```

As métricas de imagem são diagnósticas auxiliares; não substituem a inspeção dos quadros reais. Um teste headless aprovado também não comprova correção visual.

Skill para executar, analisar e modificar projetos Godot 4 **no sandbox Linux remoto do Claude**, sem instalar Godot, Docker ou qualquer ferramenta no computador do usuário.

## O que mudou nesta edição

Esta versão incorpora o caminho que foi comprovado na nova conta Claude:

- Godot 4.7.2 baixado do release oficial no GitHub e verificado por SHA-512.
- Reutilização do cache `$HOME/.cache/godot-cloud-visual-lab/godot-bin.path` e do executável 4.7.2 conhecido.
- Provisionamento feito uma única vez quando a sessão não tem o motor; nada de buscas recursivas ou testes longos de domínio antes do download.
- Xvfb + Mesa llvmpipe + renderização GL Compatibility para executar o jogo real.
- Atalho `odatt_validate.sh` que importa o projeto, executa os testes internos da V1.5 e produz seis capturas predefinidas em uma única chamada.
- `odatt_retest.sh` para testar somente os subsistemas e cenas afetados depois de cada alteração.
- Perfil ODATT com caminhos, argumentos de teste/captura e falhas de baseline já conhecidas, evitando redescoberta.
- Protocolo de implementação orientado a resultados, com contexto curto, ciclos direcionados e arquivo `RESUME.md` para continuidade.

## Instalação / atualização

1. Na conta Claude, abra **Customize → Skills**.
2. Desative/remova a versão antiga `godot-cloud-visual-lab` para evitar duas cópias com o mesmo propósito.
3. Envie este ZIP atualizado e ative a Skill.
4. Anexe o ZIP atual do seu projeto Godot e o pedido de desenvolvimento.

A instalação da Skill é feita pelo navegador. O Godot e as dependências são preparados apenas dentro do sandbox remoto do Claude.

## Como a inicialização funciona

A Skill executa esta ordem curta:

1. `get_godot_bin.sh`: consulta variável de ambiente, marcador do cache, caminho conhecido e PATH.
2. Se o Godot não estiver disponível, executa `provision_runtime.sh` uma vez. O provisionador baixa o release oficial e verifica o SHA-512.
3. Importa e roda o projeto. Só chama `doctor.sh` quando há um bloqueio real.

Não pressupõe Docker. O sandbox gerenciado do Claude já é o ambiente remoto isolado; Docker aninhado é opcional e não é necessário para o fluxo comprovado.

## Comando de baseline ODATT

Depois de extrair a pasta que contém `project.godot`:

```bash
bash scripts/odatt_validate.sh /caminho/da/raiz/do/projeto
```

No ODATT V1.5, o script usa `--teste=logica|nuvens|santuario` e a captura interna `--shot=...` quando esses pontos de entrada existem no código. As capturas padrão são Refúgio, nuvens, Santuário, encontro, companheira acordada e canto das nuvens.

## Reteste focado após uma alteração

```bash
# Fronteira e nuvens
bash scripts/odatt_retest.sh /caminho/odatt 'nuvens' 'nuvens nuvens_canto'

# Santuário e companheira
bash scripts/odatt_retest.sh /caminho/odatt 'santuario' 'santuario santuario_encontro santuario_acordada'

# Somente screenshot de uma cena
bash scripts/odatt_retest.sh /caminho/odatt '-' 'santuario'
```

Os relatórios e evidências são gravados em `godot-test-output/`. O agente deve abrir/inspecionar os PNGs; métricas de imagem não substituem visão.

## Conteúdo

```text
godot-cloud-visual-lab/
├── SKILL.md
├── README.md
├── references/
│   ├── ODATT_STYLE_AND_CONTEXT.md
│   ├── ODATT_EXECUTION_PROFILE.md
│   ├── ODATT_CHANGE_PROTOCOL.md
│   ├── ODATT_START_PROMPT.md
│   └── OPEN_SOURCE_REFERENCES.md
├── scripts/
│   ├── get_godot_bin.sh
│   ├── provision_runtime.sh
│   ├── odatt_validate.sh
│   ├── odatt_retest.sh
│   ├── doctor.sh
│   ├── run_headless_check.sh
│   ├── run_project_tests.sh
│   ├── run_visual_capture.sh
│   ├── capture_x11_session.sh
│   ├── image_metrics.py
│   ├── compare_images.py
│   ├── show_image.py
│   ├── run_in_docker.sh
│   └── validate_bundle.sh
├── tests/
│   ├── fixture/
│   └── test_odatt_validate.sh
└── container/
    ├── Dockerfile
    └── README.md
```

## Limites honestos

- O cache existe somente enquanto o sandbox/sessão o preservar; outra conversa ou conta pode exigir novo provisionamento.
- Egress de rede, apt, memória e tempo dependem da política do sandbox. A Skill não contorna bloqueios.
- Esta edição foi validada por sintaxe e por smoke test do orquestrador com um executável Godot simulado. A execução real Godot 4.7.2 + Xvfb foi comprovada na sessão Claude relatada pelo usuário, não no ambiente de empacotamento desta atualização.
- Um teste headless não é validação visual. Só declare aprovação visual depois de inspecionar o PNG real.
