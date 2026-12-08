# Publicação do Bolso

O Bolso é distribuído pelo GitHub Releases e instalado por um cask do Homebrew
mantido em [`aolivma/homebrew-tap`](https://github.com/aolivma/homebrew-tap).
Não há App Store nem notarização da Apple.

## Como funciona

Ao empurrar uma tag `v*`, o workflow [`.github/workflows/release.yml`](.github/workflows/release.yml)
faz o seguinte:

1. Injeta a versão da tag no `Resources/Info.plist`.
2. Compila um app universal (arm64 + x86_64) com `BOLSO_BUILD_ARCHS="arm64 x86_64"`.
3. Assina o bundle em modo ad-hoc.
4. Gera `Bolso-<versão>.zip` e `sha256.txt`.
5. Publica os dois arquivos em **Releases**.
6. Se o secret `TAP_GITHUB_TOKEN` existir, atualiza `version` e `sha256` do cask
   no repositório `homebrew-tap`.

## Configuração inicial (uma vez)

### 1. Repositório do tap

O repositório [`aolivma/homebrew-tap`](https://github.com/aolivma/homebrew-tap)
precisa existir e conter `Casks/bolso.rb`. O cask aponta para o asset
`Bolso-<versão>.zip` da release do repositório `aolivma/bolso`.

### 2. Token para atualizar o cask automaticamente

Sem esse token o release funciona, mas o cask precisa ser atualizado à mão.

1. Acesse <https://github.com/settings/personal-access-tokens/new>.
2. Em **Resource owner**, selecione `aolivma`.
3. Em **Repository access**, escolha **Only select repositories** e marque
   `homebrew-tap`.
4. Em **Permissions → Repository permissions**, conceda **Contents: Read and write**.
5. Gere o token e copie o valor.
6. No repositório `aolivma/bolso`, abra **Settings → Secrets and variables → Actions**
   e crie o secret `TAP_GITHUB_TOKEN` com esse valor.

### 3. (Opcional) Notarização futura

A opção atual (B) não usa conta paga da Apple. Se um dia quiser remover os avisos
do Gatekeeper, será necessário:

- conta no Apple Developer Program;
- certificado **Developer ID Application**;
- assinatura com `--options runtime --timestamp`;
- notarização com `notarytool` e `stapler`;
- remoção do `postflight_steps` que limpa a quarentena no cask.

## Publicar uma versão

```bash
git checkout main
git pull --ff-only

# Opcional: alinhar a versão usada em builds locais (o workflow usa a tag).
# Edite Resources/Info.plist e Sources/Bolso/UI/AppInfo.swift se necessário.

git tag -a v2.0.0 -m "Bolso 2.0.0"
git push origin v2.0.0
```

Acompanhe o workflow:

```bash
gh run watch
```

Ao terminar, confira:

```bash
gh release view v2.0.0
gh release download v2.0.0 --pattern sha256.txt --dir /tmp/bolso-release
cat /tmp/bolso-release/sha256.txt
```

### Se o token não estiver configurado

O workflow publica a release, mas não altera o tap. Atualize
`Casks/bolso.rb` manualmente:

```bash
git clone git@github.com:aolivma/homebrew-tap.git
cd homebrew-tap

# Copie o SHA-256 exibido em sha256.txt e a versão da tag:
#   version "2.0.0"
#   sha256 "<sha exibido em sha256.txt>"

git commit -am "bolso 2.0.0"
git push
```

## Testar a instalação

```bash
brew update
brew install --cask aolivma/tap/bolso
```

Verifique que o app abriu sem o aviso de "app danificado" e que o atributo de
quarentena foi removido:

```bash
xattr -l /Applications/Bolso.app
```

A saída não deve conter `com.apple.quarantine`.

Para atualizar e desinstalar:

```bash
brew upgrade --cask bolso
brew uninstall --cask bolso       # preserva ~/Library/Application Support/Bolso
brew uninstall --zap --cask bolso # remove também os dados
```

## Observações

- Tags devem ser numéricas no formato `vX.Y.Z` (o valor vira
  `CFBundleShortVersionString`). Evite sufixos como `-beta`.
- O app é assinado ad-hoc. Isso é suficiente para abrir, desde que o atributo de
  quarentena seja removido — o que o cask faz no `postflight`.
- O cask abre o Bolso ao final da instalação. Em `brew upgrade`/`reinstall`, o
  app é fechado e reaberto automaticamente.
- O `postflight` usa o bloco legado porque o sandbox dos `postflight_steps` não
  permite iniciar aplicativos via LaunchServices.
- Em versões muito antigas do Homebrew, o cask pode falhar ao instalar. Atualize
  o Homebrew com `brew update`.
