.ONESHELL:
SHELL := /usr/bin/env
.SHELLFLAGS := bash -euo pipefail -c
.SUFFIXES:
.DEFAULT_GOAL := ci

CONTAINER_NAME := xmllint-container

.PHONY: build/local
build/local:
	docker buildx build \
		--build-arg BUILD_DATE="$(shell date -u +%Y-%m-%dT%H:%M:%SZ)" \
		--build-arg GIT_COMMIT="$(shell git rev-parse HEAD)" \
		--build-arg BUILD_ENVIRONMENT=local \
		-t "$(CONTAINER_NAME):local" -f Dockerfile --load .

.PHONY: ci
ci:
	bash run-ci.sh

.PHONY: test/files
test/files:
	$(MAKE) build/local
	echo "[TEST] DTD"
	docker run --rm -v "$(CURDIR)/tests:/tests:ro" -w /tests "$(CONTAINER_NAME):local" \
 		xmllint --dtdvalid note.dtd --noout test-note.txt

	echo "[TEST] XSD"
	docker run --rm -v "$(CURDIR)/tests:/tests:ro" -w /tests "$(CONTAINER_NAME):local" \
		xmllint note.xsd --noout test-note.xml

	echo "[TEST] XSLT"
	docker run --rm -v "$(CURDIR)/tests:/tests:ro" -w /tests "$(CONTAINER_NAME):local" \
		xsltproc test-file.xsl

	echo "[ OK ] All files successfully tested"
