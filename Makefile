.PHONY: build test app run icon app-icon clean clean-installed uninstall

build:
	swift build

icon:
	./scripts/preview-icon.sh

app-icon:
	./scripts/generate-app-icon.sh

test:
	swift run BolsoSelfTest

app:
	./scripts/build-app.sh

run: app
	open dist/Bolso.app

clean:
	rm -rf .build dist

clean-installed:
	./scripts/clean-installed.sh

uninstall: clean-installed
