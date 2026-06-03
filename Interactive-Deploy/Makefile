SHELL := /bin/bash
.DEFAULT_GOAL := help

.PHONY: deploy destroy validate fmt-check fmt-fix clean help

help:            ## Show this help
@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) |   awk 'BEGIN {FS = ":.*?## "}; {printf "  [36m%-12s[0m %s
", $$1, $$2}' | sort

deploy:          ## Interactive deploy
@bash scripts/deploy.sh

destroy:         ## Interactive destroy
@bash scripts/destroy.sh

validate:        ## Validate all environments
@bash scripts/validate.sh all

fmt-check:       ## Check formatting
@terraform fmt -check -recursive .

fmt-fix:         ## Fix formatting
@terraform fmt -recursive .

clean:           ## Remove .terraform dirs
@find . -type d -name '.terraform' -prune -exec rm -rf {} + 2>/dev/null || true
@find . -name '.terraform.lock.hcl' -delete 2>/dev/null || true
@find . -name 'tfplan' -delete 2>/dev/null || true
