.PHONY: help install test up build

UNAME_S := $(shell uname -s 2>/dev/null || echo Windows)

ifeq ($(UNAME_S),Darwin)
	FLUTTER_PLATFORM := macos
else ifeq ($(UNAME_S),Linux)
	FLUTTER_PLATFORM := linux
else
	FLUTTER_PLATFORM := windows
endif

help:
	@echo "Available targets:"
	@echo "  make install  - Fetch Rust and Flutter dependencies"
	@echo "  make test     - Run formatting, Clippy, Rust tests, Flutter analyze, and FFI tests"
	@echo "  make up       - Run local backend server and Flutter desktop client"
	@echo "  make build    - Build release binaries for Rust workspace and host Flutter client"

install:
	cargo fetch
	cd app && flutter pub get

test:
	cargo fmt --all -- --check
	cargo clippy --workspace --all-targets -- -D warnings
	cargo test --workspace
	cargo build -p bindings-flutter
	cd app && flutter analyze && flutter test

up:
	cargo build -p bindings-flutter
	@set -e; \
	cargo run -p server & \
	SERVER_PID=$$!; \
	trap 'kill $$SERVER_PID 2>/dev/null || true' EXIT INT TERM; \
	cd app && flutter run -d $(FLUTTER_PLATFORM)

build:
	cargo build --workspace --release
	cd app && flutter build $(FLUTTER_PLATFORM) --release
ifeq ($(FLUTTER_PLATFORM),macos)
	mkdir -p app/build/macos/Build/Products/Release/dclinic_app.app/Contents/Frameworks
	cp target/release/libbindings_flutter.dylib app/build/macos/Build/Products/Release/dclinic_app.app/Contents/Frameworks/
	install_name_tool -id "@rpath/libbindings_flutter.dylib" app/build/macos/Build/Products/Release/dclinic_app.app/Contents/Frameworks/libbindings_flutter.dylib
	codesign --force --sign - app/build/macos/Build/Products/Release/dclinic_app.app/Contents/Frameworks/libbindings_flutter.dylib
	codesign --force --deep --sign - app/build/macos/Build/Products/Release/dclinic_app.app
endif
