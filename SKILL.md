---
name: godot-cloud-visual-lab
description: Execute, inspect, modify, test, and visually validate Godot 4 games inside Claude's remote Linux sandbox. Optimized ODATT workflow: cached Godot fast path, one-shot provisioning, scripted baseline and targeted retests, real Xvfb screenshots, and resumable delivery.
---

# Godot Cloud Visual Lab — fast execution edition

## Objetivo

Executar o Godot e o jogo **dentro do sandbox Linux remoto do Claude**, sem instalar nada no computador do usuário. Esta Skill deve transformar pedidos de desenvolvimento em trabalho executado e validado, não em longas rodadas de descoberta ou apenas planos.

Responda em português quando o usuário falar português. Ao receber projeto + pedido concreto de correção/implementação, comece sem pedir confirmação redundante. Preserve o projeto original e entregue arquivos atualizados e evidências.

## Regras fixas

1. **Cloud-only:** downloads, apt, Godot, Xvfb, edição, testes e screenshots ficam no sandbox remoto. Nunca peça instalação/comandos no computador do usuário.
2. **Não invente container:** o sandbox do Claude já é isolado. Use-o diretamente. Não procure Docker/Podman nem tente criar Docker aninhado, a menos que o usuário peça Docker. Nunca instale Docker.
3. **Sem redescoberta:** não faça `find /`, bateria de DNS/curl, leitura integral do projeto ou diagnóstico geral em toda tarefa. Use os atalhos abaixo.
4. **Sem falsa validação:** headless valida import/lógica, não aparência. Só declare teste visual quando o Godot real abriu sob Xvfb, gerou PNG válido e Claude inspecionou a imagem por um caminho com visão.
5. **Versão:** respeite uma versão fixada pelo projeto/usuário. Para ODATT, use 4.7.2 salvo indicação mais específica. Nunca atualize o motor automaticamente.
6. **Integridade:** preserve o ZIP original. Trabalhe numa cópia. Registre hash inicial, `git status`/diff quando houver Git. Não apague nem sobrescreva mudanças não relacionadas.
7. **Código não confiável:** não execute automaticamente scripts de terceiros do projeto. Leia scripts de entrada/teste que serão usados. O GDScript do próprio jogo será executado apenas no sandbox remoto.
8. **Persistência limitada:** o sandbox pode desaparecer entre conversas. Salve ZIP, relatório, logs, screenshots e `RESUME.md` como artefatos entregáveis.

## Atalho obrigatório de ambiente (não improvisar)

Use esta ordem, sem passos extras:

```bash
# 1) fast path: variável/cache/instalação conhecida
GODOT_BIN="$(bash <skill-dir>/scripts/get_godot_bin.sh)" || true

# 2) só se o passo 1 falhar: provisionar uma única vez no sandbox
if [ -z "$GODOT_BIN" ]; then
  GODOT_VERSION=4.7.2 bash <skill-dir>/scripts/provision_runtime.sh <project-dir>
  GODOT_BIN="$(bash <skill-dir>/scripts/get_godot_bin.sh)"
fi

# 3) confirmar versão uma vez
"$GODOT_BIN" --version
```

- `get_godot_bin.sh` consulta somente `GODOT_BIN`, o marcador `$HOME/.cache/godot-cloud-visual-lab/godot-bin.path`, o caminho conhecido da versão e `PATH`. Não varre o sistema.
- O caminho 4.7.2 já validado no Claude Cloud é `$HOME/.cache/godot-cloud-visual-lab/4.7.2/Godot_v4.7.2-stable_linux.x86_64`.
- Se o cache não existir nesta sessão, o provisionador baixa o release oficial pelo GitHub e verifica SHA-512. Sessões novas podem exigir novo download; isso não é uma falha da Skill.
- O provisionador já tenta preparar Xvfb/Mesa/ferramentas quando o sandbox permite apt como root. Não rode `apt-get` manualmente antes dele.
- Se o provisionador falhar, leia `provision.log` e reporte a causa específica. Só então use `doctor.sh` ou diagnóstico de proxy. Não teste domínios alternativos aleatoriamente.
- Não use `downloads.godotengine.org`, `godotengine.org` ou TuxFamily como espelhos: esses hosts foram bloqueados na sessão validada. O release GitHub redirecionou com sucesso para `release-assets.githubusercontent.com`.

## Fluxo ODATT pronto (uma chamada para baseline)

Quando o projeto identificado for ODATT e a cópia de trabalho estiver extraída, rode:

```bash
bash <skill-dir>/scripts/odatt_validate.sh <project-dir>
```

Esse script já executa, em sequência:

- cache lookup rápido; provisionamento uma única vez se faltar Godot;
- confirmação da versão;
- importação headless uma vez;
- testes internos existentes `logica`, `nuvens`, `santuario` quando `--teste=` está presente;
- capturas reais na resolução 1536×1024 com o comando de screenshot interno do ODATT quando `--shot=` estiver presente;
- logs e relatório compacto em `godot-test-output/baseline-*/`.

Capturas padrão: `refugio`, `nuvens`, `santuario`, `santuario_encontro`, `santuario_acordada`, `nuvens_canto`. O script pula presets específicos que não existirem na versão atual. Não rode esses seis comandos manualmente de novo.

Para um ciclo direcionado depois de uma alteração:

```bash
# Fronteira de nuvens
bash <skill-dir>/scripts/odatt_retest.sh <project-dir> 'nuvens' 'nuvens nuvens_canto'

# Santuário e companheira
bash <skill-dir>/scripts/odatt_retest.sh <project-dir> 'santuario' 'santuario santuario_encontro santuario_acordada'

# Só capturar, sem executar testes internos
bash <skill-dir>/scripts/odatt_retest.sh <project-dir> '-' 'santuario'
```

`-` pula um grupo. Para sobrescrever o conjunto de testes/capturas, use `ODATT_TESTS` ou `ODATT_CAPTURES`. Consulte `references/ODATT_EXECUTION_PROFILE.md` para os comandos e os resultados de baseline já conhecidos.

## Fluxo de trabalho para pedidos de implementação

### A. Preparar sem desperdício

1. Leia `references/ODATT_STYLE_AND_CONTEXT.md`, `references/ODATT_EXECUTION_PROFILE.md` e o planejamento mais recente anexado pelo usuário. Leia `references/ODATT_CHANGE_PROTOCOL.md` para o ciclo de trabalho.
2. Extraia o ZIP somente uma vez em uma pasta de trabalho separada. Para o ZIP V1.5 conhecido, a raiz interna é `one_day_at_the_time/`; confirme `project.godot`, não faça busca ampla.
3. Preserve o original e registre SHA-256. Não duplique a extração se a cópia desta conversa já existir e tiver o mesmo hash.
4. Rode `odatt_validate.sh` uma vez como baseline. Se o usuário já forneceu diagnóstico/capturas válidos da mesma versão e da mesma cópia, reutilize-os e rode somente os testes/capturas ausentes.
5. Inspecione visualmente as imagens PNG relevantes. Métricas automáticas não substituem inspeção.

### B. Investigar e modificar

1. Converta o pedido do usuário em uma lista curta de resultados concretos e priorize dependências: crashes/import → lógica → composição/visual → polimento.
2. Comece pela captura da cena afetada. Use `rg`/`grep` para localizar classes e símbolos; leia apenas os arquivos envolvidos e os chamadores diretos. O projeto tem muitos scripts; não leia todos.
3. Para ODATT, use a matriz de arquivos abaixo como ponto de partida; confirme os nomes na versão anexada:
   - mundo/mapa/limites: `scripts/world/mundo.gd`, `fronteira.gd`, `nuvem_fronteira.gd`;
   - Santuário/árvore/estátua: `scripts/world/santuario.gd`, `estatua_kitsune.gd`, auxiliares visuais;
   - personagem/companheira: `scripts/world/jogadora.gd`, `companheira.gd`, autoload `game.gd`;
   - transparência/vegetação: `scripts/world/copa.gdshader` e os scripts que atribuem o material.
4. Faça uma alteração coerente por vez, pequena e reversível. Não redesenhe sprites se o problema puder ser de escala, ordenação, shader ou composição.
5. Não altere a expectativa de testes só para obter aprovação. Verifique primeiro se a regra de jogo ou o teste está desatualizado.

### C. Validar cada alteração

1. Rode `odatt_retest.sh` com somente os testes e capturas afetados.
2. Inspecione a nova imagem e compare com a baseline. Não considere `image_metrics.json` prova visual.
3. Se não resolveu, faça até duas iterações focadas. Evite ciclos repetitivos sem nova hipótese.
4. No fechamento, rode os testes relevantes e as capturas finais; rode a suíte ODATT completa apenas uma vez no final se não tiver sido executada recentemente após as alterações.
5. Registre o que passou, falhou, não foi testado e se a imagem foi realmente inspecionada.

## Perfil ODATT e resultados históricos

Consulte `references/ODATT_EXECUTION_PROFILE.md`. Não redescubra:

- engine 4.7.2, caminho cache e renderizador llvmpipe/Xvfb já funcionaram;
- comandos internos `--teste=` e `--shot=` já foram usados;
- três falhas de baseline de lógica/Santuário e zero falhas no teste de nuvens foram observadas na V1.5 original. São referências históricas, não defeitos confirmados; não as “corrija” sem analisar o comportamento esperado;
- problemas visuais relatados: nuvens sobre árvores/portais, limite de interação de árvores, árvores frutíferas/machado, máscara de copas, escala e composição do Santuário, estátua, tronco, companheira em descanso.

STYLE LOCK v2 é obrigatório. Leia a referência completa antes de julgar/alterar sprites ou composição.

## Continuidade e entrega

- Mantenha `godot-test-output/RESUME.md` nos marcos principais: objetivos, arquivos modificados, testes/exit codes, capturas observadas e próximo passo exato.
- Se houver limite de uso/interrupção, continue a partir de `RESUME.md`, diffs e logs; não recomece a análise do zero.
- Gere no final: `REPORT.md`, `RESUME.md`, screenshots antes/depois, logs e ZIP completo atualizado.
- Não finalize só com trechos de código ou um diagnóstico quando o usuário pediu implementação.
- Não diga que o jogo foi “observado em tempo real”: descreva o ciclo verdadeiro como editar → executar → capturar → inspecionar → corrigir.
- Faça atualizações curtas ao usuário; não narre cada comando, consulta ou leitura.

## Quando não for ODATT

Use a mesma inicialização rápida e `run_headless_check.sh` / `run_visual_capture.sh`. Descubra a versão declarada pelo projeto e não aplique os presets ou regras visuais específicos do ODATT.
