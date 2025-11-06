# MiniChat

A real-time chat application built with Phoenix LiveView, Elixir, and PostgreSQL.

## Features

- **Real-time messaging** - Instant message delivery using Phoenix PubSub
- **Multiple chat rooms** - Create and join different conversation rooms
- **Message persistence** - All messages stored in PostgreSQL
- **Username support** - Set your display name in each room
- **Message history** - Loads last 50 messages when joining a room
- **Auto-scroll** - Automatically scrolls to newest messages

## Tech Stack

- **Elixir** 1.16
- **Phoenix** 1.8.1 with LiveView
- **PostgreSQL** 15
- **Docker** & Docker Compose

## Prerequisites

- Docker
- Docker Compose

## Getting Started

Start the application with Docker Compose:

```bash
docker-compose up
```

The application will be available at [`http://localhost:4000`](http://localhost:4000)

## Development

### Accessing the app container

```bash
docker-compose exec app sh
```

### Running commands inside the container

```bash
# Run migrations
docker-compose exec app mix ecto.migrate

# Run tests
docker-compose exec app mix test

# Open IEx console
docker-compose exec app iex -S mix

# Run precommit checks (format, compile, test)
docker-compose exec app mix precommit
```

### Stopping the application

```bash
docker-compose down
```

### Resetting the database

```bash
docker-compose exec app mix ecto.reset
```

## Learn More

* Official website: https://www.phoenixframework.org/
* Guides: https://hexdocs.pm/phoenix/overview.html
* Docs: https://hexdocs.pm/phoenix
* Forum: https://elixirforum.com/c/phoenix-forum
* Source: https://github.com/phoenixframework/phoenix
