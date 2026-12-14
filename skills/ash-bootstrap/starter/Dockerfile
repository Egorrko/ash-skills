# This file is based on these images:
#
#   - https://hub.docker.com/r/hexpm/elixir/tags - for the builder image
#     E.g.: docker.io/hexpm/elixir:1.20.5-erlang-29.1.2-debian-trixie-20261104-slim
#   - https://hub.docker.com/_/debian/tags?name=trixie-20261104-slim - for the runner image
#     E.g.: docker.io/debian:trixie-20261104-slim
#
# Find builder and runner images on Docker Hub or on Hex's Build Server (Bob).
# We recommend using Bob's Web UI to find recent tags:
#
#   - https://bob.hex.pm/docker?repo=hexpm/elixir&os=debian&sort=elixir_version,erlang_version,os_version
#
# We suggest using the same Debian version for both the builder and runner images.
#
# We suggest Debian/Ubuntu instead of Alpine to avoid production compatibility issues
# (such as DNS resolution failures, and dynamically linked NIFs/precompiled binaries).
#
# For finding packages in Debian, search on https://packages.debian.org/.

# The toolchains' versions are those of mise.toml (`mise install` locally): an ARG cannot
# read a file, so the build checks below that the two agree. A new version changes both.
ARG ELIXIR_VERSION=1.20.5
ARG OTP_VERSION=29.1.2
ARG NODE_VERSION=26.13.1
ARG DEBIAN_VERSION=trixie-20261104-slim

ARG BUILDER_IMAGE="docker.io/hexpm/elixir:${ELIXIR_VERSION}-erlang-${OTP_VERSION}-debian-${DEBIAN_VERSION}"
ARG RUNNER_IMAGE="docker.io/debian:${DEBIAN_VERSION}"
# Node from its official image on the same Debian (trixie), not Debian's older nodejs package
ARG NODE_IMAGE="docker.io/node:${NODE_VERSION}-trixie-slim"

FROM ${NODE_IMAGE} AS node

FROM ${BUILDER_IMAGE} AS builder

ARG ELIXIR_VERSION
ARG OTP_VERSION
ARG NODE_VERSION

# install build dependencies
RUN apt-get update \
  && apt-get install -y --no-install-recommends build-essential git \
  && rm -rf /var/lib/apt/lists/*

COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules/npm /usr/local/lib/node_modules/npm
RUN ln -s ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
  && ln -s ../lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx

# the versions of mise.toml, the ARGs above and the installed tools agree: a --build-arg
# that moves one of them fails here, not in production
COPY mise.toml /tmp/mise.toml
RUN set -eu; \
  grep -qx "erlang = \"${OTP_VERSION}\"" /tmp/mise.toml; \
  grep -qx "elixir = \"${ELIXIR_VERSION}-otp-${OTP_VERSION%%.*}\"" /tmp/mise.toml; \
  grep -qx "node = \"${NODE_VERSION}\"" /tmp/mise.toml; \
  test "$(node --version)" = "v${NODE_VERSION}"; \
  elixir --version | grep -q "^Elixir ${ELIXIR_VERSION} "; \
  rm /tmp/mise.toml


# prepare build dir
WORKDIR /app

# install hex + rebar
RUN mix local.hex --force \
  && mix local.rebar --force

# set build ENV
ENV MIX_ENV="prod"
# hex.pm answers slowly at times, and the default 60 s timeout fails the whole build
ENV HEX_HTTP_TIMEOUT=120

# install mix dependencies
COPY mix.exs mix.lock ./
RUN mix deps.get --only $MIX_ENV
RUN mkdir config

# copy compile-time config files before we compile dependencies
# to ensure any relevant config change will trigger the dependencies
# to be re-compiled.
COPY config/config.exs config/${MIX_ENV}.exs config/
RUN mix deps.compile

# npm runs at the project root (phoenix_vite); package.json pulls
# live_vue / live_vue_contract from deps/, so this comes after deps.get
COPY package.json package-lock.json components.json tsconfig.json ./
RUN mix assets.setup

COPY priv priv

COPY lib lib


# live_vue_contract checks <.vue> props against assets/vue at compile time
COPY assets assets

# Compile the release
RUN mix compile

# compile assets
RUN mix assets.deploy

# Changes to config/runtime.exs don't require recompiling the code
COPY config/runtime.exs config/

COPY rel rel
RUN mix release

# start a new build stage so that the final image will only contain
# the compiled release and other runtime necessities
FROM ${RUNNER_IMAGE} AS final

RUN apt-get update \
  && apt-get install -y --no-install-recommends libstdc++6 openssl libncurses6 locales ca-certificates curl \
  && rm -rf /var/lib/apt/lists/*

# Set the locale
RUN sed -i '/en_US.UTF-8/s/^# //g' /etc/locale.gen \
  && locale-gen

ENV LANG=en_US.UTF-8
ENV LANGUAGE=en_US:en
ENV LC_ALL=en_US.UTF-8

WORKDIR "/app"
RUN chown nobody /app

# set runner ENV
ENV MIX_ENV="prod"
ENV PORT=4000
# a read-only root filesystem leaves only /tmp writable
ENV RELEASE_TMP=/tmp

# Only copy the final release from the build stage
COPY --from=builder --chown=nobody:root /app/_build/${MIX_ENV}/rel/app_template ./

USER nobody

EXPOSE 4000

HEALTHCHECK --interval=30s --timeout=3s --start-period=20s \
  CMD curl -fsS "http://localhost:${PORT}/health" || exit 1

# If using an environment that doesn't automatically reap zombie processes, it is
# advised to add an init process such as tini via `apt-get install`
# above and adding an entrypoint. See https://github.com/krallin/tini for details
# ENTRYPOINT ["/tini", "--"]

CMD ["/app/bin/server"]