# syntax=docker/dockerfile:1
# check=error=true

ARG RUBY_VERSION=3.4.6
FROM docker.io/library/ruby:${RUBY_VERSION}-slim AS base

WORKDIR /rails

# Base OS deps
RUN --mount=type=cache,target=/var/cache/apt \
    apt-get update -qq && \
    apt-get install --no-install-recommends -y \
      curl libjemalloc2 libvips postgresql-client tzdata && \
    rm -rf /var/lib/apt/lists /var/cache/apt/archives

# Environnement production
ENV RAILS_ENV=production \
    RACK_ENV=production \
    BUNDLE_DEPLOYMENT=1 \
    BUNDLE_PATH=/usr/local/bundle \
    BUNDLE_WITHOUT="development:test" \
    RAILS_LOG_TO_STDOUT=1 \
    RAILS_SERVE_STATIC_FILES=1 \
    LD_PRELOAD=/usr/lib/x86_64-linux-gnu/libjemalloc.so.2

# ---------- BUILD STAGE ----------
FROM base AS build

# Deps pour compiler les gems (+ node si nécessaire)
RUN --mount=type=cache,target=/var/cache/apt \
    apt-get update -qq && \
    apt-get install --no-install-recommends -y \
      build-essential git libpq-dev libyaml-dev pkg-config && \
    rm -rf /var/lib/apt/lists /var/cache/apt/archives

# Si tu utilises jsbundling/webpack, dé-commente:
# RUN apt-get update -qq && apt-get install -y --no-install-recommends nodejs npm && \
#     rm -rf /var/lib/apt/lists /var/cache/apt/archives

# Installer les gems avec cache bundler
COPY Gemfile Gemfile.lock ./
RUN --mount=type=cache,target=/usr/local/bundle/cache \
    bundle install --jobs 4 --retry 3 && \
    rm -rf ~/.bundle "$BUNDLE_PATH"/ruby/*/cache "$BUNDLE_PATH"/ruby/*/bundler/gems/*/.git && \
    bundle exec bootsnap precompile --gemfile

# Code applicatif
COPY . .

# Normaliser les binstubs générés sous Windows
RUN chmod +x bin/* && \
    sed -i 's/\r$//' bin/* && \
    sed -i 's/ruby\.exe$/ruby/' bin/*



# Precompile bootsnap app
RUN bundle exec bootsnap precompile app/ lib/

# Precompile assets (clé injectée en env via secret)
RUN --mount=type=secret,id=rails_master_key \
    sh -lc 'export RAILS_MASTER_KEY="$(cat /run/secrets/rails_master_key)"; SECRET_KEY_BASE_DUMMY=1 ./bin/rails assets:precompile'


# ---------- RUNTIME STAGE ----------
FROM base AS app

# Copier gems + app
COPY --from=build /usr/local/bundle /usr/local/bundle
COPY --from=build /rails /rails

# User non-root
RUN groupadd --system --gid 1000 rails && \
    useradd rails --uid 1000 --gid 1000 --create-home --shell /bin/bash && \
    chown -R rails:rails db log storage tmp
USER 1000:1000

# Entrypoint prépare la DB
ENTRYPOINT ["/rails/bin/docker-entrypoint"]

# Healthcheck sur /up
HEALTHCHECK --interval=30s --timeout=3s --retries=3 \
  CMD curl -fsS http://localhost:3000/up || exit 1

# Exposer 3000 (compatible user non-root)
EXPOSE 3000

# Démarrage via thrust -> rails server sur 0.0.0.0:3000
ENV PORT=3000
CMD ["./bin/thrust", "./bin/rails", "server", "-b", "0.0.0.0", "-p", "3000"]
