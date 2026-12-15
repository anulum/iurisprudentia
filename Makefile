# SPDX-License-Identifier: AGPL-3.0-or-later
# Commercial license available
# © Concepts 1996–2026 Miroslav Šotek. All rights reserved.
# © Code 2020–2026 Miroslav Šotek. All rights reserved.
# ORCID: 0009-0009-3560-0851
# Contact: www.anulum.li | protoscience@anulum.li
# IURISPRUDENTIA — repository identity and validation foundation

.PHONY: docs licence metadata source-provenance
SHELL := /bin/bash
.SHELLFLAGS := -eu -o pipefail -c

docs: .venv/bin/mkdocs
	.venv/bin/python tools/check_documentation.py --root . --configuration-only --json
	.venv/bin/mkdocs build --strict --clean --config-file mkdocs.yml
	.venv/bin/python tools/check_documentation.py --root . --json

licence: .venv/bin/reuse
	.venv/bin/reuse --no-multiprocessing lint

metadata: .venv/bin/python
	.venv/bin/python tools/check_repository_metadata.py --root . --json

source-provenance: .venv/bin/python
	.venv/bin/python tools/check_source_provenance.py --root . --json

.PHONY: native-tools native-tools-check

native-tools-check: .venv/bin/python
	.venv/bin/python tools/bootstrap_native_tools.py --root . --json

native-tools: .venv/bin/python .tool-cache/native-downloads/actionlint_1.7.12_linux_amd64.tar.gz .tool-cache/native-downloads/gitleaks_8.30.1_linux_x64.tar.gz
	.venv/bin/python tools/bootstrap_native_tools.py --root . --install --json

.tool-cache/native-downloads/actionlint_1.7.12_linux_amd64.tar.gz:
	mkdir -p .tool-cache/native-downloads
	curl --fail --location --proto '=https' --tlsv1.2 --max-time 90 --max-filesize 2353908 --output $@.part https://github.com/rhysd/actionlint/releases/download/v1.7.12/actionlint_1.7.12_linux_amd64.tar.gz || { rm -f -- $@.part; exit 1; }
	printf '%s  %s\n' '8aca8db96f1b94770f1b0d72b6dddcb1ebb8123cb3712530b08cc387b349a3d8' '$@.part' | sha256sum --check --strict || { rm -f -- $@.part; exit 1; }
	mv $@.part $@

.tool-cache/native-downloads/gitleaks_8.30.1_linux_x64.tar.gz:
	mkdir -p .tool-cache/native-downloads
	curl --fail --location --proto '=https' --tlsv1.2 --max-time 90 --max-filesize 8230402 --output $@.part https://github.com/gitleaks/gitleaks/releases/download/v8.30.1/gitleaks_8.30.1_linux_x64.tar.gz || { rm -f -- $@.part; exit 1; }
	printf '%s  %s\n' '551f6fc83ea457d62a0d98237cbad105af8d557003051f41f3e7ca7b3f2470eb' '$@.part' | sha256sum --check --strict || { rm -f -- $@.part; exit 1; }
	mv $@.part $@

.PHONY: dependencies

dependencies: .venv/bin/python
	.venv/bin/python tools/check_dependency_alignment.py --root . --json

.PHONY: workflows inventory preflight ci hook-check source-audit dependency-audits sbom test-ci

workflows: .venv/bin/python
	.venv/bin/python tools/check_workflow_policy.py --root . --json

inventory: .venv/bin/python
	.venv/bin/python tools/check_repository_inventory.py --root . --mode verify --json

preflight: .venv/bin/python
	.venv/bin/python tools/preflight.py --root . --profile local-scaffold --json

ci: preflight

hook-check: .venv/bin/pre-commit
	.venv/bin/pre-commit run --all-files --show-diff-on-failure

dependency-audits: .venv/bin/pip-audit
	.venv/bin/pip-audit --strict --require-hashes --no-deps --disable-pip --cache-dir .tool-cache/pip-audit --progress-spinner off --timeout 15 -r requirements-dev.txt
	.venv/bin/pip-audit --strict --require-hashes --no-deps --disable-pip --cache-dir .tool-cache/pip-audit --progress-spinner off --timeout 15 -r requirements-rejection.txt

source-audit: dependencies source-provenance workflows native-tools-check .venv/bin/bandit .venv/bin/zizmor
	.venv/bin/python tools/preflight_checks.py --root . --check gitleaks --json
	.venv/bin/bandit -r tools -q
	.tool-cache/native/bin/actionlint -color -shellcheck=
	.venv/bin/zizmor --offline --no-config --no-ignores --strict-collection .github/workflows
	$(MAKE) dependency-audits

sbom: dependencies .venv/bin/cyclonedx-py .venv/bin/reuse
	mkdir -p .tool-cache/reports
	.venv/bin/cyclonedx-py environment .venv/bin/python --output-reproducible --output-format JSON --output-file .tool-cache/reports/tooling.cdx.json
	.venv/bin/python tools/preflight_checks.py --root . --check source-spdx --json

test-ci: .venv/bin/python
	mkdir -p .tool-cache/ci-coverage .tool-cache/reports
	COVERAGE_FILE=$(CURDIR)/.tool-cache/ci-coverage/data .venv/bin/python -m coverage erase
	COVERAGE_FILE=$(CURDIR)/.tool-cache/ci-coverage/data .venv/bin/python -m coverage run --branch --parallel-mode -m pytest -q --basetemp=.tool-cache/ci-tests
	COVERAGE_FILE=$(CURDIR)/.tool-cache/ci-coverage/data .venv/bin/python -m coverage combine .tool-cache/ci-coverage
	COVERAGE_FILE=$(CURDIR)/.tool-cache/ci-coverage/data .venv/bin/python -m coverage report --fail-under=100
	COVERAGE_FILE=$(CURDIR)/.tool-cache/ci-coverage/data .venv/bin/python -m coverage json -o .tool-cache/reports/coverage.json

.PHONY: development link-check editorial
development:
	test ! -L .venv
	mkdir -p .tool-cache/{tmp,uv-cache,pre-commit,reports,devcontainer}
	curl --fail --location --proto '=https' --tlsv1.2 --max-time 120 --max-filesize 25000000 -o .tool-cache/devcontainer/uv.tar.gz https://github.com/astral-sh/uv/releases/download/0.13.8/uv-x86_64-unknown-linux-gnu.tar.gz
	printf '%s  %s\n' 5acfd9177cfecf0bf87578f059728215ccc884388988f55f7a65041b57387d91 .tool-cache/devcontainer/uv.tar.gz | sha256sum --check --strict
	tar -xzf .tool-cache/devcontainer/uv.tar.gz -C .tool-cache/devcontainer --strip-components=1 uv-x86_64-unknown-linux-gnu/uv
	.tool-cache/devcontainer/uv venv --python 3.15.2 .venv
	.tool-cache/devcontainer/uv pip sync --require-hashes --build-constraints requirements-dev.txt --python .venv/bin/python requirements-dev.txt
	.tool-cache/devcontainer/uv venv --python 3.12.14 .tool-cache/python-rejection
	.tool-cache/devcontainer/uv pip sync --require-hashes --python .tool-cache/python-rejection/bin/python requirements-rejection.txt
	$(MAKE) native-tools quality-tools

link-check: docs
	lychee --offline --root-dir .tool-cache/site .tool-cache/site

editorial:
	yamllint .github/workflows
	taplo check pyproject.toml REUSE.toml
	vale README.md docs/ARCHITECTURE.md

.PHONY: quality-tools security-checks web-checks
QUALITY := .tool-cache/quality

quality-tools:
	mkdir -p $(QUALITY)
	cd $(QUALITY) && curl -fsSL --proto '=https' --proto-redir '=https' --max-time 120 -o typos.tar.gz https://github.com/crate-ci/typos/releases/download/v1.53.0/typos-v1.53.0-x86_64-unknown-linux-musl.tar.gz
	cd $(QUALITY) && echo 'e9f7ad767336661a22b4977e929bdb8fef3d3d1ddb630e0cace651058e762681  typos.tar.gz' | sha256sum --check --strict
	cd $(QUALITY) && tar -xOf typos.tar.gz ./typos > typos && chmod 755 typos

security-checks:
	mkdir -p $(QUALITY)
	cd $(QUALITY) && curl -fsSL --proto '=https' --proto-redir '=https' --max-time 120 -o osv-scanner https://github.com/google/osv-scanner/releases/download/v2.7.1/osv-scanner_linux_amd64
	cd $(QUALITY) && echo 'fb7dab19a8bd9bbe5c3189f09d4b7ee1820c9553a23bac202648a56efd2f6ee8  osv-scanner' | sha256sum --check --strict
	cd $(QUALITY) && curl -fsSL --proto '=https' --proto-redir '=https' --max-time 120 -o semgrep.whl https://files.pythonhosted.org/packages/0b/79/02f1fcff3b474a5f46d3502f51c894bf4f1d99e401061474b0bf4cb723f0/semgrep-1.189.0-cp310.cp311.cp312.cp313.cp314.cp315.py310.py311.py312.py313.py314.py315-none-manylinux_2_34_x86_64.whl
	cd $(QUALITY) && echo '9e811f0c93b0ca03a3c7400aa9ba9626ff665ca077172070a0d0f97c45f88739  semgrep.whl' | sha256sum --check --strict
	cd $(QUALITY) && unzip -p semgrep.whl '*/semgrep/bin/semgrep-core' > osemgrep && unzip -joq semgrep.whl '*/semgrep/bin/libs/*' -d libs && chmod 755 osemgrep osv-scanner
	$(QUALITY)/osemgrep scan --experimental --metrics off --config .semgrep.yml --error --jobs 2 tools
	$(QUALITY)/osv-scanner scan --lockfile=requirements-dev.txt --lockfile=requirements-rejection.txt --lockfile=.github/web-checks/package-lock.json

web-checks: docs
	mkdir -p $(QUALITY)/web
	cp .github/web-checks/package*.json $(QUALITY)/web/
	npm ci --ignore-scripts --no-audit --no-fund --prefix $(QUALITY)/web
	$(QUALITY)/web/node_modules/.bin/markdownlint-cli2 README.md docs/ARCHITECTURE.md docs/index.md docs/THREAT_MODEL.md
	for page in index.html ARCHITECTURE/index.html THREAT_MODEL/index.html; do PUPPETEER_EXECUTABLE_PATH="$$(command -v google-chrome)" $(QUALITY)/web/node_modules/.bin/pa11y --runner axe "file://$(CURDIR)/.tool-cache/site/$$page"; done
