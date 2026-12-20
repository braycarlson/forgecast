set dotenv-load
set shell := ["sh", "-c"]
set windows-shell := ["powershell.exe", "-c"]

iex := if os_family() == "windows" { "iex.bat" } else { "iex" }

[doc('Stop and remove the development UI container')]
[group('frontend')]
app-dev-down:
    docker compose --profile dev stop app-dev
    docker compose --profile dev rm -f app-dev

[doc('Start the development UI container with the dev profile')]
[group('frontend')]
app-dev-up:
    docker compose --profile dev up --build app-dev

[doc('Stop and remove the production UI container')]
[group('frontend')]
app-down:
    docker compose stop app
    docker compose rm -f app

[doc('Start the production UI container, assuming the database and API are running')]
[group('frontend')]
app-up:
    docker compose up --build app

[doc('Compile the backend')]
build:
    mix compile

[doc('Compile the backend with warnings treated as errors, and type-check the frontend inside the development container')]
check:
    mix compile --warnings-as-errors
    docker compose --profile dev exec app-dev bun run type-check

[doc('Run the continuous integration pipeline')]
ci:
    mix format --check-formatted
    docker compose --profile dev exec app-dev bun run lint
    mix compile --warnings-as-errors
    docker compose --profile dev exec app-dev bun run type-check
    mix test

[doc('Start Postgres only for local development')]
[group('docker')]
db:
    docker compose up db

[doc('Run Ecto migrations inside the Docker container')]
[group('docker')]
docker-migrate:
    docker compose exec api bin/forgecast eval "Forgecast.Release.migrate()"

[doc('Remove all Docker containers and volumes, then rebuild from scratch')]
[group('docker')]
docker-reset:
    docker compose --profile dev down -v
    docker compose up --build

[doc('Stop all Docker services')]
[group('docker')]
down:
    docker compose down

[doc('Lint and auto-fix the frontend inside the development container')]
fix:
    docker compose --profile dev exec app-dev bun run lint:fix

[doc('Generate deploy token for GitHub Actions auto-deploy')]
[group('fly')]
fly-ci:
    bash deploy.sh ci

[doc('Open a remote IEx console on the deployed app')]
[group('fly')]
fly-console:
    bash deploy.sh console

[doc('Create and attach the Fly Postgres + TimescaleDB database')]
[group('fly')]
fly-db:
    bash deploy.sh db

[doc('Destroy and recreate the Fly Postgres database')]
[group('fly')]
fly-db-reset:
    bash deploy.sh db-reset

[doc('Deploy to Fly.io')]
[group('fly')]
fly-deploy:
    bash deploy.sh deploy

[doc('Destroy the Fly.io app and database')]
[group('fly')]
fly-destroy:
    bash deploy.sh destroy

[doc('Run migrations on the deployed app')]
[group('fly')]
fly-migrate:
    bash deploy.sh migrate

[doc('Set Fly.io secrets from .env')]
[group('fly')]
fly-secrets:
    bash deploy.sh secrets

[doc('Full first-time setup: app + db + volume + secrets + deploy')]
[group('fly')]
fly-setup:
    bash deploy.sh setup

[doc('Show Fly.io app, db, and volume status')]
[group('fly')]
fly-status:
    bash deploy.sh status

[doc('Format all Elixir files')]
fmt:
    mix format

[doc('Lint the frontend with tigerstyle-lsp and with eslint inside the development container, and check the Elixir format')]
lint:
    tigerstyle-lsp check ui/src --format concise
    docker compose --profile dev exec app-dev bun run lint
    mix format --check-formatted

[default]
[doc('List every recipe')]
list:
    @just --list

[doc('Tail logs for all Docker services')]
[group('docker')]
logs:
    docker compose logs -f

[doc('Tail logs for a specific Docker service: just logs-service <service>')]
[group('docker')]
logs-service service:
    docker compose logs -f {{ service }}

[doc('Run pending Ecto migrations')]
[group('database')]
migrate:
    mix ecto.migrate

[doc('Generate a new Ecto migration: just migration <name>')]
[group('database')]
migration name:
    mix ecto.gen.migration {{ name }}

[doc('Drop, create, and migrate the database from scratch')]
[group('database')]
reset:
    mix ecto.reset

[doc('Rollback the last Ecto migration')]
[group('database')]
rollback:
    mix ecto.rollback

[doc('Start the backend with an interactive shell')]
run:
    {{ iex }} -S mix

[doc('Seed the database with fake repos: just seed [count]')]
[group('database')]
seed count="1000000":
    mix run priv/repo/seed.exs -- {{ count }}

[doc('Install all dependencies and set up the database')]
setup:
    mix deps.get
    mix ecto.create
    mix ecto.migrate
    bun install --cwd ui

[doc('Run the full test suite')]
[group('test')]
test:
    mix test

[doc('Run tests with coverage reporting')]
[group('test')]
test-coverage:
    mix test --cover

[doc('Run only tests that failed on the last run')]
[group('test')]
test-failed:
    mix test --failed

[doc('Run tests excluding those tagged as slow')]
[group('test')]
test-fast:
    mix test --exclude slow

[doc('Run a specific test file: just test-file <file>')]
[group('test')]
test-file file:
    mix test {{ file }}

[doc('Run a specific test file at a given line number: just test-line <file> <line>')]
[group('test')]
test-line file line:
    mix test {{ file }}:{{ line }}

[doc('Run the full test suite with detailed output')]
[group('test')]
test-verbose:
    mix test --trace

[doc('Start the UI development server')]
ui-run:
    bun run --cwd ui dev

[doc('Start all services including the production UI')]
[group('docker')]
up:
    docker compose up --build
