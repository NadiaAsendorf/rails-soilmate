---
paths:
  - "config/puma.rb"
  - "config/queue.yml"
  - "config/database.yml"
  - "config/deploy.yml"
  - "Procfile"
  - "docs/deploy-heroku.md"
  - "spec/config/**"
---
# Deploying to Heroku

Loaded only when working on the files above (see the rules index in CLAUDE.md).

**Deploying**: Heroku, one Basic web dyno (512 MB) and one Postgres database (Solid Queue's tables in it, jobs inside Puma with `SOLID_QUEUE_IN_PUMA=true`, memory cache, async Action Cable). Solid Queue runs as threads in the Puma process (`solid_queue_mode :async` in `config/puma.rb`, 2 job threads in `config/queue.yml`, DB pool 12 in `config/database.yml`, checked by `spec/config/solid_queue_in_puma_spec.rb`): the default fork mode added four Ruby processes and hit R14 (memory quota exceeded) after ~2 hours. Don't switch back to fork mode or add worker processes without checking memory. Steps, config vars and the memory notes in `docs/deploy-heroku.md`.
