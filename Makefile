.DEFAULT_GOAL := help

.PHONY: help
help:
	@printf '%s\n' 'make test: build and run the test suite with ci/build' 'make clean: remove local build outputs'

.PHONY: clean
clean:
	@for artifact in ./build; do \
	  if test -L "$$artifact" || { test -e "$$artifact" && ! test -d "$$artifact"; }; then \
	    printf 'make clean: %s must be a local build directory\n' "$$artifact" >&2; exit 1; \
	  fi; \
	done
	rm -rf -- ./build

.PHONY: test
test:
	ci/build
