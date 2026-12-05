.DEFAULT_GOAL := help

.PHONY: help
help:
	@printf '%s\n' 'make test: build and run the test suite with ci/build' 'make test-ci: run make test in the musl toolchain image with the owned CMake from OWNED_TOOLS_DIR' 'make clean: remove local build outputs'

.PHONY: clean
clean:
	@for artifact in ./build; do \
	  if test -L "$$artifact" || { test -e "$$artifact" && ! test -d "$$artifact"; }; then \
	    printf 'make clean: %s must be a local build directory\n' "$$artifact" >&2; exit 1; \
	  fi; \
	done
	rm -rf -- ./build

MUSL_TOOLCHAIN_IMAGE ?= ghcr.io/joshuarli/musl-toolchain@sha256:5f6f992eb3c671fde7f41bdd93b07da10ba96bb5a476d99544ad21d6f0dfe9f7
OWNED_TOOLS_DIR ?= $(RUNNER_TEMP)/laputa-tools
OWNED_TOOLS_PATH := $(shell printf '%s\n' "$$PATH" | tr ':' '\n' | grep -F '$(OWNED_TOOLS_DIR)/' | paste -sd: -)

.PHONY: test
test:
	ci/build

# The musl toolchain image's clang++.cfg ends with --unwindlib=none, so C++
# exception support needs libunwind requested explicitly.
.PHONY: test-ci
test-ci:
	docker run --rm --init -v "$(CURDIR):/src:ro" -v "$(OWNED_TOOLS_DIR):$(OWNED_TOOLS_DIR):ro" \
	  --tmpfs /builddir:rw,exec -w /builddir -e OWNED_TOOLS_PATH="$(OWNED_TOOLS_PATH)" \
	  -e BUILDDIR=/builddir -e CCACHE_LOC=/src -e CMAKE_PARAMS="-D CMAKE_BUILD_TYPE=CI" \
	  -e LDFLAGS=--unwindlib=libunwind \
	  $(MUSL_TOOLCHAIN_IMAGE) sh -c 'PATH="$$OWNED_TOOLS_PATH:$$PATH" exec make -C /src test'
