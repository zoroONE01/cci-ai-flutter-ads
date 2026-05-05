.PHONY: help bootstrap clean get test analyze format lint build run coverage doctor feature app tools

# FVM Flutter command
FLUTTER := fvm flutter
DART := fvm dart

help: ## Show this help message
	@echo 'Usage: make [target]'
	@echo ''
	@echo 'Available targets:'
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-20s\033[0m %s\n", $$1, $$2}'

# Setup and initialization
bootstrap: ## Bootstrap the project with melos
	@echo "📦 Bootstrapping project..."
	@melos bootstrap

clean: ## Clean all packages
	@echo "🧹 Cleaning all packages..."
	@melos clean
	@find . -name "*.iml" -type f -delete
	@find . -name ".flutter-plugins" -type f -delete
	@find . -name ".flutter-plugins-dependencies" -type f -delete
	@find . -name ".packages" -type f -delete
	@find . -name "pubspec.lock" -type f -delete

get: ## Get dependencies for all packages
	@echo "📥 Getting dependencies..."
	@melos get

tools: ## Get dependencies for tools package (src/tools)
	@echo "🛠️  Getting dependencies for tools package..."
	@cd src/tools && $(DART) pub get

upgrade: ## Upgrade dependencies for all packages
	@echo "⬆️  Upgrading dependencies..."
	@melos upgrade

upgrade-major: ## Upgrade dependencies to major versions for all packages
	@echo "⬆️  Upgrading dependencies (major versions)..."
	@melos run upgrade-major

outdated: ## Check for outdated dependencies
	@echo "🔍 Checking for outdated dependencies..."
	@melos outdated

# Code quality
analyze: ## Run analyzer on all packages
	@echo "🔍 Analyzing code..."
	@melos analyze

format: ## Format code in all packages
	@echo "✨ Formatting code..."
	@melos format

format-check: ## Check code formatting
	@echo "🔍 Checking code format..."
	@melos run format:check

lint: ## Run linter on all packages
	@echo "🔍 Linting code..."
	@melos lint

lint-fix: ## Fix linting issues
	@echo "🔧 Fixing lint issues..."
	@melos run lint:fix

# Testing
test: ## Run tests in all packages
	@echo "🧪 Running tests..."
	@melos test

test-coverage: ## Run tests with coverage
	@echo "🧪 Running tests with coverage..."
	@melos run test:coverage

coverage: ## Generate coverage report
	@echo "📊 Generating coverage report..."
	@melos run coverage

# Build
build: ## Run build_runner in packages that need it
	@echo "🏗️  Building code..."
	@melos build

watch: ## Watch build_runner in packages that need it
	@echo "👀 Watching for changes..."
	@melos watch

# Run apps
run-main: ## Run the main app
	@echo "🚀 Running main app..."
	@cd src/apps/base_app && $(FLUTTER) run

# Common workflows
check: format-check analyze test ## Run all checks (format, analyze, test)

fix: format lint-fix ## Fix formatting and linting issues

setup: bootstrap get ## Setup project from scratch

rebuild: clean setup ## Clean and setup project from scratch

doctor: ## Run flutter doctor
	@echo "🏥 Running Flutter doctor..."
	@$(FLUTTER) doctor -v

# Version management
version: ## Version packages using melos
	@echo "🏷️  Versioning packages..."
	@melos version

publish: ## Publish packages (dry run)
	@echo "📦 Publishing packages (dry run)..."
	@melos publish --dry-run

publish-force: ## Publish packages (for real)
	@echo "📦 Publishing packages..."
	@melos publish --no-dry-run

# Project creation
new: ## Create a new project from template (usage: make new bloc my_project [--path /custom/path])
	@TEMPLATE=$(word 2,$(MAKECMDGOALS)); DIR=$(word 3,$(MAKECMDGOALS)); \
	if [ -z "$$TEMPLATE" ] || [ -z "$$DIR" ]; then \
		echo "Usage: make new <template> <directory> [--path <destination-path>]"; \
		echo "Examples:"; \
		echo "  make new bloc my_app"; \
		echo "  make new riverpod my_app --path ~/Projects"; \
		exit 1; \
	fi; \
	PATH_ARG=""; \
	if [ "$(word 4,$(MAKECMDGOALS))" = "--path" ]; then \
		PATH_VALUE=$(word 5,$(MAKECMDGOALS)); \
		if [ -n "$$PATH_VALUE" ]; then \
			PATH_ARG="--path $$PATH_VALUE"; \
		fi; \
	fi; \
	REMOTE_ARG=""; \
	for i in 4 5 6 7 8; do \
		if [ "$(word $$i,$(MAKECMDGOALS))" = "--git-remote" ]; then \
			REMOTE_VALUE=$(word $$(($$i + 1)),$(MAKECMDGOALS)); \
			if [ -n "$$REMOTE_VALUE" ]; then \
				REMOTE_ARG="--git-remote $$REMOTE_VALUE"; \
			fi; \
		fi; \
	done; \
	echo "🆕 Creating new project with template $$TEMPLATE in $$DIR"; \
	if [ -n "$$PATH_ARG" ]; then \
		echo "   Destination: $$PATH_VALUE"; \
	fi; \
	melos run new $$TEMPLATE $$DIR $$PATH_ARG $$REMOTE_ARG

feature: ## Create a new feature package (usage: make feature feature_name [--path packages/path] [--description "desc"])
	@FEATURE_NAME=$(word 2,$(MAKECMDGOALS)); \
	if [ -z "$$FEATURE_NAME" ]; then \
		echo "Usage: make feature <feature_name> [--path <packages-path>] [--description <description>]"; \
		echo "Examples:"; \
		echo "  make feature feature_product"; \
		echo "  make feature feature_cart --path custom/packages"; \
		echo "  make feature feature_payment --description \"Payment processing feature\""; \
		exit 1; \
	fi; \
	ARGS="$$FEATURE_NAME"; \
	i=3; \
	while [ $$i -le $(words $(MAKECMDGOALS)) ]; do \
		ARG=$$(word $$i,$(MAKECMDGOALS)); \
		if [ "$$ARG" = "--path" ]; then \
			i=$$((i + 1)); \
			PATH_VALUE=$$(word $$i,$(MAKECMDGOALS)); \
			ARGS="$$ARGS --path $$PATH_VALUE"; \
		elif [ "$$ARG" = "--description" ]; then \
			i=$$((i + 1)); \
			DESC_VALUE=$$(word $$i,$(MAKECMDGOALS)); \
			ARGS="$$ARGS --description \"$$DESC_VALUE\""; \
		elif [ "$$ARG" = "--git-remote" ]; then \
			i=$$((i + 1)); \
			REMOTE_VALUE=$$(word $$i,$(MAKECMDGOALS)); \
			ARGS="$$ARGS --git-remote $$REMOTE_VALUE"; \
		elif [ "$$ARG" = "--non-interactive" ]; then \
			ARGS="$$ARGS --non-interactive"; \
		fi; \
		i=$$((i + 1)); \
	done; \
	echo "🎯 Creating new feature package: $$FEATURE_NAME"; \
	melos run feature $$ARGS

app: ## Create a new Flutter app (usage: make app app_name [--org com.company] [--description "desc"])
	@APP_NAME=$(word 2,$(MAKECMDGOALS)); \
	if [ -z "$$APP_NAME" ]; then \
		echo "Usage: make app <app_name> [--org <organization>] [--description <description>]"; \
		echo "Examples:"; \
		echo "  make app my_app"; \
		echo "  make app admin_app --org com.mycompany"; \
		echo "  make app customer_app --description \"Customer facing app\""; \
		exit 1; \
	fi; \
	ARGS="$$APP_NAME"; \
	i=3; \
	while [ $$i -le $(words $(MAKECMDGOALS)) ]; do \
		ARG=$$(word $$i,$(MAKECMDGOALS)); \
		if [ "$$ARG" = "--org" ]; then \
			i=$$((i + 1)); \
			ORG_VALUE=$$(word $$i,$(MAKECMDGOALS)); \
			ARGS="$$ARGS --org $$ORG_VALUE"; \
		elif [ "$$ARG" = "--description" ]; then \
			i=$$((i + 1)); \
			DESC_VALUE=$$(word $$i,$(MAKECMDGOALS)); \
			ARGS="$$ARGS --description \"$$DESC_VALUE\""; \
		elif [ "$$ARG" = "--git-remote" ]; then \
			i=$$((i + 1)); \
			REMOTE_VALUE=$$(word $$i,$(MAKECMDGOALS)); \
			ARGS="$$ARGS --git-remote $$REMOTE_VALUE"; \
		elif [ "$$ARG" = "--non-interactive" ]; then \
			ARGS="$$ARGS --non-interactive"; \
		fi; \
		i=$$((i + 1)); \
	done; \
	echo "📱 Creating new Flutter app: $$APP_NAME"; \
	melos run app $$ARGS

# Dummy target to absorb extra arguments
%:
	@:
