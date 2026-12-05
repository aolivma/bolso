.PHONY: build test app run clean

build:
	swift build

test:
	swift run BolsoSelfTest

app:
	./scripts/build-app.sh

run: app
	open dist/Bolso.app

clean:
	rm -rf .build dist
