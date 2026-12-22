PRESET ?= asan
BUILD_DIR := build-$(PRESET)$(LIT_BUILD_SUFFIX)
PRESETS := asan tsan plain release

SRC_DIRS := tests tools
SRC := $(shell find $(SRC_DIRS) -type f \( -name '*.cpp' -o -name '*.hpp' \))
TIDY_SRC := $(filter %.cpp,$(SRC))

.DEFAULT_GOAL := build

.PHONY: configure
configure:
	cmake --preset "$(PRESET)"

.PHONY: build
build: configure
	cmake --build "$(BUILD_DIR)"
	ln -sfn "$(CURDIR)/$(BUILD_DIR)/compile_commands.json" compile_commands.json

.PHONY: rebuild
rebuild: configure
	cmake --build "$(BUILD_DIR)" --clean-first
	ln -sfn "$(CURDIR)/$(BUILD_DIR)/compile_commands.json" compile_commands.json

.PHONY: test
test: build
	ctest --test-dir "$(BUILD_DIR)" --output-on-failure

.PHONY: test-only
test-only: export TEST_REGEX := $(value PATTERN)
test-only:
	ctest --test-dir "$(BUILD_DIR)" --output-on-failure -R "$$TEST_REGEX"

.PHONY: tidy-lint
tidy-lint: build
	echo $(TIDY_SRC) | tr ' ' '\n' | xargs -P$(shell nproc) -n1 clang-tidy -p "$(BUILD_DIR)"

.PHONY: fmt-lint
fmt-lint:
	clang-format --style=file --dry-run --Werror $(SRC)
	editorconfig-checker

.PHONY: lint
lint: fmt-lint tidy-lint

.PHONY: format
format:
	clang-format --style=file -i $(SRC)

.PHONY: all
all: lint test

.PHONY: clean clean-all
clean:
	$(if $(findstring /,$(BUILD_DIR)),$(error Build directory name must not contain '/'))
	$(RM) -r -- "$(BUILD_DIR)"
	@test -e compile_commands.json || $(RM) -- compile_commands.json

clean-all:
	$(RM) -r -- $(PRESETS:%="build-%$(LIT_BUILD_SUFFIX)")
	@test -e compile_commands.json || $(RM) -- compile_commands.json
