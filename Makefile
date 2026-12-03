# Copyright 2025, 2026 Philipp Stephani
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

.POSIX:
.PHONY: all check clean
.PHONY: MODULE.bazel.lock example/MODULE.bazel.lock
.PHONY: docs/def.md
.SUFFIXES:

SHELL = /bin/sh

BAZEL = bazel
BAZELFLAGS =
GO = $(BAZEL) run $(BAZELFLAGS) -- @rules_go//go
STATICCHECK = $(GO) tool staticcheck

all: MODULE.bazel.lock example/MODULE.bazel.lock
	$(BAZEL) build $(BAZELFLAGS) -- //...
	cd example && $(BAZEL) build $(BAZELFLAGS) -- //...

check: all
	$(BAZEL) test $(BAZELFLAGS) -- //... $(EXCLUDE_TESTS:%=-%)
	$(STATICCHECK) ./...
        # Example test, expected to fail
	cd example && ! $(BAZEL) test $(BAZELFLAGS) -- //:license_test

clean:
	$(BAZEL) clean
	cd example && $(BAZEL) clean

MODULE.bazel.lock:
	$(BAZEL) mod graph > /dev/null

example/MODULE.bazel.lock:
	cd example && $(BAZEL) mod graph > /dev/null

docs/def.md:
	$(BAZEL) build $(BAZELFLAGS) //docs:def.gen.md
	cp bazel-bin/docs/def.gen.md $@
