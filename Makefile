.DEFAULT_GOAL := help

.PHONY: help
help:
	@printf '%s\n' 'make test: build and run the test suite with ci/build' 'make test-ci: run make test in the musl toolchain image' 'make clean: remove local build outputs'

.PHONY: clean
clean:
	@for artifact in ./build; do \
	  if test -L "$$artifact" || { test -e "$$artifact" && ! test -d "$$artifact"; }; then \
	    printf 'make clean: %s must be a local build directory\n' "$$artifact" >&2; exit 1; \
	  fi; \
	done
	rm -rf -- ./build

MUSL_TOOLCHAIN_IMAGE ?= ghcr.io/joshuarli/musl-toolchain@sha256:5f6f992eb3c671fde7f41bdd93b07da10ba96bb5a476d99544ad21d6f0dfe9f7

.PHONY: test
test:
	ci/build

.PHONY: test-ci
test-ci:
	docker run --rm --init -v "$(CURDIR):/src:ro" --tmpfs /builddir:rw,exec -w /builddir \
	  -e BUILDDIR=/builddir -e CCACHE_LOC=/src -e CMAKE_PARAMS="-D CMAKE_BUILD_TYPE=CI" \
	  $(MUSL_TOOLCHAIN_IMAGE) make -C /src test
