# Bolso

Gerenciador de área de transferência para macOS, nativo e local-first. Fica na barra de menus, captura textos e imagens copiados em qualquer aplicativo e permite reutilizá-los com um clique.

![status](https://img.shields.io/badge/macOS-13%2B-blue) ![swift](https://img.shields.io/badge/Swift-6-orange)

## Instalação

Requer macOS 13 ou superior e [Homebrew](https://brew.sh).

```bash
brew tap aolivma/tap
brew install --cask bolso
```

O Bolso é distribuído fora da App Store e sem notarização da Apple. O cask remove o atributo de quarentena durante a instalação para evitar o bloqueio do Gatekeeper. Se o app ainda for bloqueado, execute:

```bash
xattr -dr com.apple.quarantine /Applications/Bolso.app
```

Para atualizar:

```bash
brew upgrade --cask bolso
```

Para desinstalar preservando o histórico:

```bash
brew uninstall --cask bolso
```

Para remover também os dados:

```bash
brew uninstall --zap --cask bolso
```

## Recursos

- Ícone na barra de menus, sem janela no Dock (`LSUIElement`).
- Captura automática de textos e imagens (PNG/TIFF).
- Histórico com no mínimo **500 itens**, configurável até 5.000.
- Deduplicação por **SHA-256**: copiar algo repetido move o item para o topo, sem duplicar.
- Busca instantânea por texto e etiquetas, ignorando acentos e maiúsculas.
- Filtros **Tudo / Imagens / Textos** e filtro de favoritos.
- Favoritos preservados pela limpeza automática.
- Etiquetas livres e múltiplas por item.
- Clique esquerdo copia e fecha, devolvendo o foco ao app anterior.
- Clique direito: copiar, favoritar, etiquetar ou excluir.
- Data e hora do último registro em cada item.
- Inicialização junto com o sistema (SMAppService ou LaunchAgent).
- Pausa de captura para momentos sensíveis.
- 100% local: nenhuma rede, telemetria ou conta.

A especificação completa de produto e arquitetura está em [`SPEC.md`](SPEC.md).

## Requisitos

- macOS 13 ou superior.
- Swift 6 / Command Line Tools (o projeto foi validado apenas com CLT, sem Xcode).
- Nenhuma dependência externa.

## Como compilar e executar

```bash
make app
open dist/Bolso.app
```

O script `scripts/build-app.sh` compila em release, monta `dist/Bolso.app`, copia o `Info.plist` e aplica assinatura ad-hoc.

> Recomendação: mova `dist/Bolso.app` para `/Applications` **antes** de abrir pela primeira vez. Assim o item de inicialização automática já aponta para o caminho definitivo. Se mover depois, desligue e ligue novamente “Iniciar com o sistema”.

O build usa a arquitetura nativa da máquina. Para gerar um binário universal (arm64 + x86_64), é necessário o Xcode; o SwiftPM com apenas Command Line Tools não inclui o `xcbuild` exigido pelo build multi-arquitetura.

```bash
BOLSO_BUILD_ARCHS="arm64 x86_64" ./scripts/build-app.sh
```

É esse comando que o workflow de release usa.

Para desenvolvimento:

```bash
swift build
swift run Bolso
```

## Testes

Como o ambiente atual tem apenas Command Line Tools (sem o framework XCTest), os testes são um executável de autoteste:

```bash
make test
# ou
swift run BolsoSelfTest
```

O autoteste cobre captura, deduplicação, busca sem acentos, filtros, etiquetas, imagens, poda do histórico e preservação de favoritos.

## Publicação

As releases são geradas pelo GitHub Actions a partir de uma tag `v*`:

```bash
git tag v2.0.0
git push origin v2.0.0
```

O workflow compila o app universal, assina em modo ad-hoc, publica `Bolso-<versão>.zip` em **Releases** e, se o secret `TAP_GITHUB_TOKEN` estiver configurado, atualiza o cask em [`aolivma/homebrew-tap`](https://github.com/aolivma/homebrew-tap).

O passo a passo completo, inclusive a criação do token, está em [`RELEASING.md`](RELEASING.md).

## Dados e privacidade

- Banco: `~/Library/Application Support/Bolso/bolso.sqlite`
- Imagens completas: `~/Library/Application Support/Bolso/Images/`
- Miniaturas ficam no SQLite para listagem rápida.
- Tipos marcados como confidenciais/transitórios pelo macOS são ignorados.
- Nenhum dado sai do computador.

Para testes isolados, use um diretório temporário:

```bash
BOLSO_DATA_DIR=/tmp/bolso-dev BOLSO_SKIP_LOGIN_ITEM=1 swift run Bolso
```

Para abrir o painel automaticamente ao iniciar (útil para desenvolvimento de UI):

```bash
BOLSO_DATA_DIR=/tmp/bolso-dev BOLSO_SKIP_LOGIN_ITEM=1 BOLSO_SHOW_ON_LAUNCH=1 swift run Bolso
```

## Inicialização com o sistema

Na primeira execução do `.app`, o Bolso tenta registrar-se via `SMAppService` (macOS 13+). Se o build local não permitir, cria um LaunchAgent em `~/Library/LaunchAgents/com.bolso.app.login.plist`.

O item pode ser ligado/desligado pelo menu de engrenagem ou pelo clique direito no ícone da barra. Se o macOS exigir aprovação, confira **Ajustes do Sistema → Geral → Itens de Login**.

## Estrutura

```
Sources/
├── BolsoCore/          # biblioteca testável
│   ├── Models/         # ClipItemSummary, ItemKind, ItemFilter
│   ├── Storage/        # SQLite, SQLQueries e ClipStore
│   ├── Services/       # captura, imagens, login, instância única
│   └── Support/        # caminhos, normalização, datas e CoreStrings
├── Bolso/              # app (AppKit + SwiftUI)
│   ├── BolsoMain.swift
│   ├── AppDelegate.swift
│   ├── PopoverController.swift
│   ├── ClipboardViewModel.swift
│   └── UI/             # views, Theme e UIStrings
└── BolsoSelfTest/      # testes executáveis
```

## Limitações conhecidas

- Sem atalho global (decidido para a v1.0).
- Copiar e fechar, sem auto-colagem (não exige permissão de Acessibilidade).
- Imagens não passam por OCR, então a busca nelas é por etiqueta.
- Conteúdo copiado e substituído em menos de 0,4 s pode não ser capturado (polling do pasteboard).
- Textos acima de 5 MB e imagens acima de 50 MB são ignorados.
- Se o `.app` for movido, reative a inicialização com o sistema para atualizar o caminho do LaunchAgent.
