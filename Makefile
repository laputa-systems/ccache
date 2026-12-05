MUSL_TOOLCHAIN_IMAGE ?= ghcr.io/joshuarli/musl-toolchain@sha256:5f6f992eb3c671fde7f41bdd93b07da10ba96bb5a476d99544ad21d6f0dfe9f7

.PHONY: test
test:
	ci/build

.PHONY: test-ci
test-ci:
	docker run --rm --init -v "$(CURDIR):/src:ro" --tmpfs /builddir:rw,exec -w /builddir \
	  -e BUILDDIR=/builddir -e CCACHE_LOC=/src -e CMAKE_PARAMS="-D CMAKE_BUILD_TYPE=CI" \
	  $(MUSL_TOOLCHAIN_IMAGE) make -C /src test
