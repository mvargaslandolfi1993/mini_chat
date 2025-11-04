FROM elixir:1.16-alpine

RUN apk add --no-cache build-base git nodejs npm inotify-tools openssl postgresql-client

RUN mix local.hex --force && mix local.rebar --force

# Install Phoenix generator
RUN mix archive.install hex phx_new --force

WORKDIR /app

EXPOSE 4000

# Bootstrap Phoenix if needed, then start server
CMD ["sh", "-lc", "if [ ! -f mix.exs ]; then mix phx.new . --app mini_chat --database postgres --no-install; fi && mix deps.get && mix ecto.create && mix phx.server"]