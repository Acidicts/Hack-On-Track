# syntax=docker/dockerfile:1
# check=error=true

# This Dockerfile is designed for production, not development.
#
# Build:
#   docker build -t back_on_track .
#
# Run (provide the Rails master key or a SECRET_KEY_BASE and database/redis URLs):
#   docker run -d -p 3000:3000 \
#     -e RAILS_MASTER_KEY=<value from config/master.key> \
#     -e DATABASE_URL=postgres://... \
#     -e REDIS_URL=redis://... \
#     --name back_on_track back_on_track

ARG RUBY_VERSION=4.0.10
FROM docker.io/library/ruby:$RUBY_VERSION-slim AS base

# Rails app lives here
WORKDIR /rails

# Install base runtime packages
RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y curl libjemalloc2 libvips42 libpq5 libyaml-0-2 && \
    rm -rf /var/lib/apt/lists /var/cache/apt/archives

# Set production environment
ENV RAILS_ENV="production" \
    BUNDLE_DEPLOYMENT="1" \
    BUNDLE_PATH="/usr/local/bundle" \
    BUNDLE_WITHOUT="development:test"

# Throw-away build stage to reduce size of final image
FROM base AS build

# Install packages needed to build gems
RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y build-essential git libpq-dev libyaml-dev pkg-config && \
    rm -rf /var/lib/apt/lists /var/cache/apt/archives

# Install application gems
COPY Gemfile Gemfile.lock ./
RUN gem install bundler -v 4.0.20 && \
    bundle install && \
    rm -rf ~/.bundle/ "${BUNDLE_PATH}"/ruby/*/cache "${BUNDLE_PATH}"/ruby/*/bundler/gems/*/.git

# Copy application code
COPY . .

# Precompile assets for production without requiring the real master key
RUN SECRET_KEY_BASE_DUMMY=1 ALLOWED_HOSTS=localhost ./bin/rails assets:precompile

# Final stage for app image
FROM base

# Copy built artifacts: gems and application
COPY --from=build /usr/local/bundle /usr/local/bundle
COPY --from=build /rails /rails

# Run as a non-root user for security
RUN groupadd --system --gid 1000 rails && \
    useradd rails --uid 1000 --gid 1000 --create-home --shell /bin/bash && \
    chown -R rails:rails db log storage tmp
USER 1000:1000

# Entrypoint prepares the database on server start
ENTRYPOINT ["/rails/bin/docker-entrypoint"]

# Start the Puma server by default
EXPOSE 3000
CMD ["./bin/rails", "server"]
