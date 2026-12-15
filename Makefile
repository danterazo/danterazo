.PHONY: deps fix format check deploy refresh

# aliases
fix: format
refresh: deploy

# commands
deploy:
	@bash scripts/deploy.sh

deps:
	@if ! git diff --quiet HEAD -- package.json package-lock.json; then \
		printf 'Commit or discard existing dependency changes before running make deps.\n' >&2; \
		exit 1; \
	fi
	git -c merge.autostash=false pull --ff-only
	npm update --include=dev
	npm ci --include=dev
	@if ! git diff --quiet HEAD -- package.json package-lock.json; then \
		git commit --only -m "Update dependencies" -- package.json package-lock.json; \
	else \
		printf 'No dependency changes to commit.\n'; \
	fi
	git push

format:
	node scripts/format-readme.mjs
	node scripts/format-json.mjs
	node_modules/.bin/prettier --write "**/*.{mjs,yml,yaml}"

check:
	node scripts/format-readme.mjs --check
	node scripts/format-json.mjs --check
	node_modules/.bin/prettier --check "**/*.{mjs,yml,yaml}"
