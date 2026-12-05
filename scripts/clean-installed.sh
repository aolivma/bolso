#!/usr/bin/env bash
# Remove a versão instalada do Bolso sem apagar o histórico do usuário.
#
# Uso:
#   ./scripts/clean-installed.sh
#
# Variáveis opcionais:
#   BOLSO_APP_PATHS  lista separada por ":" de bundles a remover (útil em testes)
#   HOME             diretório base para localizar o LaunchAgent
set -euo pipefail

APP_NAME="Bolso.app"
LOGIN_AGENT="$HOME/Library/LaunchAgents/com.bolso.app.login.plist"

if [[ -n "${BOLSO_APP_PATHS:-}" ]]; then
    IFS=':' read -r -a APP_PATHS <<< "$BOLSO_APP_PATHS"
else
    APP_PATHS=(
        "/Applications/$APP_NAME"
        "$HOME/Applications/$APP_NAME"
    )
fi

removed=0
failed=0

# Encerra uma instância em execução para permitir a remoção limpa do bundle.
if pgrep -x "Bolso" >/dev/null 2>&1; then
    pkill -x "Bolso" >/dev/null 2>&1 || true
    printf 'Instância em execução encerrada.\n'
fi

# Remove o LaunchAgent criado pelo fallback de inicialização com o sistema.
if [[ -f "$LOGIN_AGENT" ]]; then
    launchctl bootout "gui/$(id -u)" "$LOGIN_AGENT" >/dev/null 2>&1 || \
        launchctl unload "$LOGIN_AGENT" >/dev/null 2>&1 || true
    rm -f "$LOGIN_AGENT"
    printf 'LaunchAgent removido: %s\n' "$LOGIN_AGENT"
    removed=1
fi

for app in "${APP_PATHS[@]}"; do
    [[ -n "$app" ]] || continue
    [[ -d "$app" ]] || continue

    if rm -rf "$app"; then
        printf 'Aplicativo removido: %s\n' "$app"
        removed=1
    else
        printf 'Não foi possível remover: %s\n' "$app" >&2
        printf 'Verifique as permissões ou execute com sudo.\n' >&2
        failed=1
    fi
done

if [[ $removed -eq 0 ]]; then
    printf 'Nenhuma instalação antiga do Bolso foi encontrada.\n'
else
    printf 'Versão antiga removida. O histórico em ~/Library/Application Support/Bolso foi preservado.\n'
fi

exit "$failed"
