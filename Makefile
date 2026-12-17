# -*- mode: Makefile; -*-

#  This program is free software: you can redistribute it and/or modify
#  it under the terms of the Affero GNU General Public License as
#  published by the Free Software Foundation, either version 3 of the
#  License, or (at your option) any later version.
#
#  This program is distributed in the hope that it will be useful, but
#  WITHOUT ANY WARRANTY; without even the implied warranty of
#  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.
#  See the Affero GNU General Public License for more details.
#
#  You should have received a copy of the Affero GNU General Public License
#  along with this program.  If not, see <https://www.gnu.org/licenses/>.

DOCKER ?= docker
IMAGE ?= conao3/mustache
TAG ?= latest
TAGS := latest

.PHONY: all build check allbuild push allpush clean clear-image .make/build-latest .make/push-latest

all:
	@printf '%s\n' 'make build (or make check) - build and smoke-test the image' \
	  'make allbuild              - build and smoke-test all supported tags' \
	  'make push (or make allpush) - explicitly publish the supported tags' \
	  'make clear-image          - remove this image and its Alpine alias locally'

build check: .make/build-$(TAG)
allbuild: $(TAGS:%=.make/build-%)
push: .make/push-$(TAG)
allpush: $(TAGS:%=.make/push-%)

.make/build-latest:
	$(DOCKER) build --tag "$(IMAGE):latest" --file Dockerfiles/Dockerfile-latest .
	DOCKER="$(DOCKER)" sh scripts/smoke-test.sh "$(IMAGE):latest"

.make/push-latest: .make/build-latest
	$(DOCKER) tag "$(IMAGE):latest" "$(IMAGE):alpine-latest"
	$(DOCKER) push "$(IMAGE):latest"
	$(DOCKER) push "$(IMAGE):alpine-latest"

clear-image:
	@set -e; for tag in alpine-latest latest; do \
	  if $(DOCKER) image inspect "$(IMAGE):$$tag" >/dev/null 2>&1; then \
	    $(DOCKER) image rm "$(IMAGE):$$tag"; \
	  fi; \
	done

clean:
	rm -rf .make
