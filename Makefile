# Novel Translator — dev shortcuts.
# Config is per-environment and passed via --dart-define-from-file.

LOCAL_CONFIG   := config/app-config.local.json
STAGING_CONFIG := config/app-config.staging.json

# Device to run on. Override, e.g. `make run-local DEVICE=macos`.
DEVICE ?= chrome

.DEFAULT_GOAL := help

.PHONY: help
help: ## List available targets
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) \
		| awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-18s\033[0m %s\n", $$1, $$2}'

## ---- Setup ----

.PHONY: setup
setup: ## Bootstrap gitignored config files from the example templates
	@test -f $(LOCAL_CONFIG)   || cp config/app-config.local.example.json   $(LOCAL_CONFIG)   && echo "ready: $(LOCAL_CONFIG)"
	@test -f $(STAGING_CONFIG) || cp config/app-config.staging.example.json $(STAGING_CONFIG) && echo "ready: $(STAGING_CONFIG)"

.PHONY: get
get: ## flutter pub get
	flutter pub get

## ---- Run ----

.PHONY: run
run:
	flutter run --dart-define-from-file=$(LOCAL_CONFIG)

.PHONY: run-local
run-local: ## Run against localhost (DEVICE=chrome by default)
	flutter run -d $(DEVICE) --dart-define-from-file=$(LOCAL_CONFIG)

.PHONY: run-staging
run-staging: ## Run in release against staging
	flutter run --release -d $(DEVICE) --dart-define-from-file=$(STAGING_CONFIG)

## ---- Build ----

.PHONY: build-local
build-local: ## Build a debug APK against localhost
	flutter build apk --debug --dart-define-from-file=$(LOCAL_CONFIG)

.PHONY: build-staging
build-staging: ## Build a release APK against staging
	flutter build apk --release --dart-define-from-file=$(STAGING_CONFIG)

## ---- Codegen & quality ----

.PHONY: gen
gen: ## Run build_runner once (freezed / json_serializable)
	dart run build_runner build --delete-conflicting-outputs

.PHONY: watch
watch: ## Run build_runner in watch mode
	dart run build_runner watch --delete-conflicting-outputs

.PHONY: analyze
analyze: ## Static analysis
	flutter analyze

.PHONY: test
test: ## Run tests
	flutter test

.PHONY: format
format: ## Format all Dart sources
	dart format lib test

.PHONY: clean
clean: ## flutter clean
	flutter clean
