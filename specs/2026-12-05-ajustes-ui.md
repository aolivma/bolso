# Ajustes de UI — Ícone, identidade e Sobre o Bolso

**ID:** SPEC-UI-2026-12-05  
**Data:** 05/12/2026  
**Status:** Implementado — validação automatizada concluída  
**Plataforma:** macOS 13 ou superior  
**Escopo:** interface do aplicativo Bolso (AppKit + SwiftUI)  
**Documento base:** `SPEC.md` (não alterado)

---

## 1. Objetivo

Refinar a identidade visual do Bolso e tornar as informações do aplicativo acessíveis
diretamente pela interface, sem alterar o comportamento de captura, armazenamento,
busca, filtros, favoritos, etiquetas ou configurações existentes.

Este documento cobre cinco ajustes:

1. Substituição do ícone da barra de menus por um ícone personalizado.
2. Exibição do nome do aplicativo no título do painel.
3. Exibição do nome do aplicativo no menu de configuração.
4. Inclusão de um botão e de um item de menu que abrem a janela “Sobre o Bolso”.
5. Ícone próprio do aplicativo para Finder, Aplicativos e Dock quando aplicável.

---

## 2. Princípios

- **Aditivo:** nenhum fluxo existente deve mudar de comportamento.
- **Nativo:** usar AppKit, SwiftUI e SF Symbols já disponíveis no macOS 13.
- **Sem dependências:** não adicionar bibliotecas externas.
- **Sem rede:** a janela Sobre não faz requisições, não abre links e não coleta dados.
- **Acessível:** todo controle novo deve ter rótulo/descrição de acessibilidade e tooltip.
- **Tema automático:** o ícone da barra deve ser template e acompanhar claro/escuro.
- **Local-first:** nenhuma informação do usuário é exibida ou transmitida.

---

## 3. Requisitos funcionais

### RF-UI-01 — Ícone personalizado da barra de menus

- O ícone atual (`doc.on.clipboard`) deve ser substituído por um desenho próprio.
- O desenho deve remeter ao **bolso traseiro de uma calça jeans**: contorno com
  topo quase reto e levemente curvo, laterais afunilando para baixo, cantos
  inferiores arredondados e base em V suave.
- O ícone deve ter acabamento monocromático (template), com contorno externo e uma
  costura tracejada interna, preservando legibilidade em 18 × 18 pt.
- O ícone do aplicativo deve usar duas fileiras de costura, rebites nos cantos
  superiores e textura diagonal de denim.
- O ícone deve ser desenhado vetorialmente, sem depender de arquivo de imagem externo
  ou de recurso de bundle.
- O ícone deve se adaptar automaticamente aos temas claro e escuro.
- A descrição de acessibilidade continua sendo “Bolso”.
- O tooltip continua sendo “Bolso — gerenciador de área de transferência”.
- O estado pausado continua esmaecendo o ícone (`appearsDisabled`).

### RF-UI-02 — Nome do aplicativo no título do painel

- O cabeçalho do popover deve exibir o nome do aplicativo antes do título da seção.
- Formato visual: `BOLSO · RECENTES`.
  - `BOLSO`: peso mais forte, cor primária.
  - `·`: separador discreto, cor terciária.
  - `RECENTES`: mesmo estilo atual, cor secundária.
- O título existente “RECENTES” e sua função permanecem inalterados.
- O conjunto deve caber em uma única linha no cabeçalho de 400 pt sem deslocar os
  botões de favoritos, informações e configurações.

### RF-UI-03 — Nome do aplicativo no menu de configuração

- O menu da engrenagem deve começar com uma linha informativa, não clicável,
  contendo o nome e a versão do aplicativo: `Bolso 1.0.0`.
- A linha deve ser visualmente distinta dos comandos (item desabilitado).
- Um separador deve isolar essa linha do restante do menu.
- Todos os comandos atuais permanecem na mesma ordem e com o mesmo comportamento:
  pausar/retomar, iniciar com o sistema, limite do histórico, limpar histórico e sair.

### RF-UI-04 — Botão de informações no cabeçalho

- Adicionar um botão com o símbolo `info.circle` no cabeçalho.
- Posição: entre o botão de favoritos e o menu de configurações.
- Tooltip: “Sobre o Bolso”.
- Descrição de acessibilidade: “Sobre o Bolso”.
- Ação: fechar o popover e abrir a janela “Sobre o Bolso”.
- O botão deve usar o mesmo tamanho e estilo dos demais ícones do cabeçalho.

### RF-UI-05 — Item “Sobre o Bolso” no menu de configuração

- Adicionar o item “Sobre o Bolso” ao menu da engrenagem.
- O item deve usar o ícone `info.circle`.
- Posição: antes de “Sair do Bolso”, separado dos demais comandos por um divisor.
- Ação: idêntica ao botão do cabeçalho (fechar o popover e abrir a janela Sobre).

### RF-UI-06 — Janela “Sobre o Bolso”

- A janela deve ser nativa, não modal, com barra de título, botão de fechar e
  tamanho fixo (não redimensionável).
- Título da janela: “Sobre o Bolso”.
- A janela deve ser centralizada na tela ao abrir e trazida para frente.
- Uma segunda abertura deve reutilizar a mesma janela, sem criar duplicatas.
- Fechar a janela não encerra o aplicativo.
- Conteúdo mínimo:
  - ícone personalizado do Bolso em versão colorida;
  - nome “Bolso”;
  - versão e build;
  - descrição curta do aplicativo;
  - destaques: captura de textos e imagens, histórico com busca/filtros/favoritos/
    etiquetas e funcionamento 100% local;
  - nota de privacidade;
  - copyright;
  - botão “Fechar”.
- O botão “Fechar” e o atalho `Esc` devem fechar a janela.
- Não deve haver links, downloads ou qualquer acesso à rede.

### RF-UI-07 — Origem da versão

- A versão deve ser lida de `CFBundleShortVersionString` e o build de
  `CFBundleVersion` no `Info.plist` do bundle.
- Quando executado fora do `.app` (por exemplo, `swift run`), usar os valores de
  fallback `1.0.0` e `1`.
- O formato exibido é `Versão 1.0.0 (build 1)`.

### RF-UI-08 — Ícone do aplicativo (Finder, Aplicativos e Dock)

- O aplicativo deve ter um ícone próprio em `Resources/AppIcon.icns`, registrado no
  `Info.plist` por `CFBundleIconFile = AppIcon`.
- O ícone deve reutilizar o desenho do bolso de jeans, em versão colorida:
  tile arredondado com gradiente azul jeans, bolso preenchido em denim, contorno
  escuro, costura dupla clara, textura diagonal e rebites de cobre.
- O ícone deve ser gerado em todos os tamanhos exigidos pelo macOS:
  16, 32, 128, 256, 512 e 1024 px (incluindo variantes `@2x`).
- O ícone deve aparecer no Finder, em Aplicativos e no Dock **quando o app for
  fixado ou exibido nesses contextos**.
- O aplicativo continua como agente de barra de menus (`LSUIElement = true`), sem
  ícone permanente no Dock e sem janela principal.
- `NSApp.applicationIconImage` deve usar a mesma arte para manter consistência em
  janelas e no alternador de apps quando aplicável.
- O script `scripts/generate-app-icon.swift` deve permitir regenerar o `.icns`.
- O script `scripts/build-app.sh` deve copiar o `.icns` para
  `Bolso.app/Contents/Resources/` e gerá-lo automaticamente caso ainda não exista.

---

## 4. Especificação visual

### 4.1 Ícone da barra de menus

| Atributo | Valor |
|---|---|
| Área nominal | 18 × 18 pt |
| Margem interna | ~0,6 pt |
| Traço externo | ~1,15 pt, cantos arredondados |
| Costura interna | ~0,55 pt, tracejada, deslocada ~1,2 pt para dentro |
| Cor | preto com transparência (template) |
| Forma | bolso jeans: topo quase reto, laterais afuniladas, base suave em V |
| Estilo | contorno, sem preenchimento |

O desenho é vetorial e gerado em código por `NSImage` com *drawing handler*, o que
mantém nitidez em telas Retina e dispensa asset externo.

### 4.2 Ícone colorido da janela Sobre

- Reutiliza a mesma geometria do bolso.
- Fundo: tile arredondado com gradiente azul jeans e textura diagonal.
- Bolso: preenchimento em denim mais claro, contorno escuro e sombra sutil.
- Costura: duas fileiras claras tracejadas.
- Rebites: dois círculos de cobre nos cantos superiores.
- Tamanho de exibição na janela: 88 × 88 pt.

### 4.3 Título do painel

| Elemento | Tipografia | Cor |
|---|---|---|
| `BOLSO` | system 11 pt bold | primária |
| `·` | system 11 pt regular | terciária |
| `RECENTES` | system 11 pt semibold, tracking 0.7 | secundária |

Espaçamento entre os elementos: 6 pt. O bloco fica alinhado à esquerda; os botões
permanecem alinhados à direita.

### 4.4 Cabeçalho

Ordem dos controles, da esquerda para a direita:

1. Título `BOLSO · RECENTES`
2. Espaçador flexível
3. Favoritos (estrela)
4. Informações (`info.circle`)
5. Configurações (engrenagem)

### 4.5 Menu de configuração

```
Bolso 1.0.0          (desabilitado)
──────────────────
Pausar captura
Iniciar com o sistema
Limite do histórico ▸
──────────────────
Limpar histórico…
──────────────────
Sobre o Bolso
Sair do Bolso
```

### 4.6 Janela Sobre

- Largura: 360 pt.
- Altura: 480 pt.
- Layout vertical centralizado no topo e texto alinhado à esquerda no corpo.
- Fundo: cor de janela do sistema.
- Botão “Fechar” com destaque padrão (`keyboardShortcut(.defaultAction)`).

### 4.7 Ícone do aplicativo

| Atributo | Valor |
|---|---|
| Canvas | 1024 × 1024 px |
| Tile | retângulo arredondado de 900 px, raio ~210 px |
| Fundo | gradiente azul jeans com textura diagonal |
| Bolso | preenchido em denim mais claro, contorno escuro e sombra |
| Costura | duas fileiras claras tracejadas |
| Rebites | dois pequenos círculos cor de cobre nos cantos superiores |
| Sombra | externa sutil para profundidade no Finder/Dock |
| Texto | nenhum |

O arquivo final é `Resources/AppIcon.icns`. A janela Sobre usa a mesma arte,
renderizada em 88 × 88 pt.

---

## 5. Comportamento e fluxos

### 5.1 Abrir Sobre pelo cabeçalho

```
Usuário clica em info.circle
        ↓
Popover fecha (sem devolver foco ao app anterior)
        ↓
Janela Sobre é centralizada e trazida para frente
        ↓
Usuário lê as informações e fecha por botão ou Esc
```

### 5.2 Abrir Sobre pelo menu

```
Usuário abre a engrenagem
        ↓
Clica em “Sobre o Bolso”
        ↓
Menu fecha, popover fecha
        ↓
Janela Sobre é centralizada e trazida para frente
```

### 5.3 Reabertura

- Se a janela já existir, apenas trazê-la para frente.
- Não recriar a janela a cada clique.

---

## 6. Plano técnico

### 6.1 Arquivos novos

| Arquivo | Responsabilidade |
|---|---|
| `Sources/Bolso/UI/PocketIcon.swift` | Geometria e renderização vetorial do bolso; ícone template da barra e ícone colorido da janela Sobre. |
| `Sources/Bolso/UI/AppInfo.swift` | Leitura de versão/build do bundle com fallback para desenvolvimento. |
| `Sources/Bolso/UI/AboutView.swift` | Conteúdo SwiftUI da janela Sobre. |
| `Sources/Bolso/AboutWindowController.swift` | Criação, reutilização e apresentação da janela Sobre. |
| `Resources/AppIcon.icns` | Ícone do aplicativo para Finder, Aplicativos e Dock quando aplicável. |
| `scripts/generate-app-icon.swift` | Geração reproduzível do `.icns` a partir do desenho vetorial. |
| `specs/2026-12-05-ajustes-ui.md` | Este documento. |

### 6.2 Arquivos alterados de forma aditiva

| Arquivo | Alteração |
|---|---|
| `Sources/Bolso/UI/UIStrings.swift` | Novos textos de cabeçalho, menu e janela Sobre. |
| `Sources/Bolso/UI/Theme.swift` | Novas fontes, dimensões, ícones e cores do selo. |
| `Sources/Bolso/UI/ClipboardPopoverView.swift` | Título com nome do app, botão de informações, item no menu e closure `onShowAbout`. |
| `Sources/Bolso/PopoverController.swift` | Repasse da closure `onShowAbout`. |
| `Sources/Bolso/AppDelegate.swift` | Uso do ícone personalizado, criação da janela Sobre e tratamento da ação. |
| `Resources/Info.plist` | Registro de `CFBundleIconFile = AppIcon`. |
| `scripts/build-app.sh` | Cópia do `AppIcon.icns` para o bundle. |

### 6.3 O que não muda

- Estrutura do banco e migrações.
- Captura, polling, deduplicação, poda e limites.
- Busca, filtros, favoritos, etiquetas e menu de contexto das linhas.
- Atalhos, comportamento de fechar popover e devolução de foco ao copiar.
- Configurações de inicialização com o sistema e pausa.
- Política de ativação `.accessory` / `LSUIElement = true`: o app continua sem
  ícone permanente no Dock.
- `SPEC.md`, `README.md` e demais documentos existentes.

---

## 7. Critérios de aceite

- [ ] A barra de menus exibe o bolso jeans personalizado em vez de `doc.on.clipboard`.
- [ ] O ícone é monocromático, nítido em Retina e legível em tema claro e escuro.
- [ ] O ícone fica esmaecido quando a captura está pausada.
- [ ] O cabeçalho exibe `BOLSO · RECENTES` sem quebrar linha ou deslocar botões.
- [ ] O menu de configuração exibe `Bolso 1.0.0` como linha não clicável no topo.
- [ ] O cabeçalho exibe o botão `info.circle` entre favoritos e engrenagem.
- [ ] O menu de configuração exibe “Sobre o Bolso” antes de “Sair do Bolso”.
- [ ] Ambos os caminhos abrem a janela “Sobre o Bolso”.
- [ ] A janela exibe ícone, nome, versão/build, descrição, destaques, privacidade,
      copyright e botão Fechar.
- [ ] A janela é reutilizada e centralizada em aberturas subsequentes.
- [ ] `Esc` e o botão “Fechar” fecham a janela.
- [ ] O `.app` exibe o ícone do bolso no Finder e em Aplicativos.
- [ ] O ícone do app é exibido no Dock quando o app for fixado/exibido nesse contexto.
- [ ] O app continua sem ícone permanente no Dock e sem janela principal.
- [ ] Nenhuma funcionalidade existente sofre regressão.
- [ ] `swift build` e `swift run BolsoSelfTest` concluem sem erros.
- [ ] `make app` gera um bundle com `Contents/Resources/AppIcon.icns`.

---

## 8. Verificação

1. `swift build`
2. `swift run BolsoSelfTest`
3. `swift scripts/generate-app-icon.swift` (quando o desenho do ícone mudar)
4. `make app`
5. Execução visual:
   ```bash
   BOLSO_DATA_DIR=/tmp/bolso-ui-spec BOLSO_SKIP_LOGIN_ITEM=1 BOLSO_SHOW_ON_LAUNCH=1 swift run Bolso
   ```
6. Conferir manualmente:
   - ícone na barra;
   - título do painel;
   - cabeçalho com três ações à direita;
   - menu da engrenagem;
   - janela Sobre, reabertura e fechamento com `Esc`;
   - tema claro e escuro;
   - pausa esmaecendo o ícone;
   - ícone do `.app` no Finder/Aplicativos;
   - presença no Dock apenas quando o app for fixado/exibido nesse contexto.

---

## 9. Riscos e decisões

| Risco / decisão | Tratamento |
|---|---|
| Ícone muito detalhado em 18 pt | Limitar-se a contorno externo + uma costura tracejada, sem detalhes internos. |
| Costura tracejada perder nitidez | Traço fino com antialiasing e desenho vetorial; validar em Retina. |
| Popover fechar ao abrir a janela | Fechar o popover explicitamente antes de apresentar a janela e não restaurar o foco anterior. |
| Versão ausente em `swift run` | Fallback explícito `1.0.0` / `1`. |
| Janela duplicada | Controller mantém uma única instância de `NSWindow`. |
| Acesso à rede acidental | Nenhum link ou chamada de rede; conteúdo estático. |
| Ícone do app desatualizado em relação ao desenho da barra | `scripts/generate-app-icon.swift` reproduz a mesma geometria e deve ser executado ao alterar o bolso. |
| Cache de ícone do Finder | Em builds locais, o Finder pode manter o ícone antigo até o bundle ser movido/recarregado; validar em uma cópia nova do `.app`. |

---

## 10. Fora de escopo

- Mudar a política de ativação para `.regular` ou exibir ícone permanente no Dock.
- Notarização, distribuição pública ou publicação na App Store.
- Novos idiomas além do pt-BR.
- Links para site, repositório ou atualizações.
- Alterações em captura, armazenamento, busca ou desempenho.

---

## 11. Registro de implementação

- Implementado em 05/12/2026.
- `swift build` concluído sem erros.
- `make test` concluído com 38 verificações e 0 falhas.
- `make app` gera o bundle com `Contents/Resources/AppIcon.icns`.
- Inicialização do `.app` validada sem encerramento inesperado.
- Pré-visualizações geradas para o ícone da barra e para a janela Sobre.
- Desenho revisado em 05/12/2026 para seguir a referência de bolso jeans, com
  contorno trapezoidal, costura dupla, rebites de cobre e textura diagonal.
- O `SPEC.md` existente permaneceu inalterado; a nova especificação está em
  `specs/2026-12-05-ajustes-ui.md`.
- Pendente de conferência visual manual: popover completo em tema claro/escuro e
  menu da engrenagem no ambiente do usuário.
