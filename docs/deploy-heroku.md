# Deploying Soilmate to Heroku

The app is set up for Heroku with **one web dyno and one Postgres database**:

- `Procfile`: the web dyno runs Puma; every deploy runs `bin/rails db:migrate` first (release phase).
- One database (`DATABASE_URL`, given by Heroku Postgres). Solid Queue's tables live in it
  (`db/migrate/*_create_solid_queue_tables.rb`). The cache is in memory (it only keeps the weather for
  30 minutes) and Action Cable uses the `async` adapter (nothing is broadcast yet).
- Background jobs (`config/recurring.yml`: the daily care top-up at 3am and the weather check at 4pm) run
  inside the web dyno when `SOLID_QUEUE_IN_PUMA=true`, as **threads in the Puma process** (`solid_queue_mode
  :async` in `config/puma.rb`), with 2 job threads (`config/queue.yml`). See "Memory" below for why.
- HTTPS is forced (`config.force_ssl`); Heroku's router handles the certificate.

## First deploy

Run these from the project folder (you need the Heroku CLI and to be logged in: `heroku login`).
Replace `soilmate-demo` with your app's name.

```bash
heroku create soilmate-demo --region eu
heroku addons:create heroku-postgresql:essential-0 --app soilmate-demo
```

Config vars (the master key is read straight from the file, so it never shows on screen). `APP_HOST` is the
address `heroku create` printed: Heroku adds a random suffix, e.g. `soilmate-78fa1dba1b9d.herokuapp.com`.

```bash
heroku config:set RAILS_MASTER_KEY="$(cat config/master.key)" --app soilmate-demo
heroku config:set SOLID_QUEUE_IN_PUMA=true APP_HOST=soilmate-demo-1234abcd.herokuapp.com --app soilmate-demo
heroku config:set OPENAI_API_KEY=your-key --app soilmate-demo   # optional: without it the app plans without AI
```

`AI_MODEL` is optional (see `config/initializers/ruby_llm.rb`).

Deploy the `main` branch (or another branch with `git push heroku my-branch:main`) and add the demo data:

```bash
git push heroku main
heroku run bin/rails db:seed --app soilmate-demo
heroku open --app soilmate-demo
```

`db:seed` deletes **everything** first, so run it only on a brand-new app. On an app people already use, load or
refresh the demo accounts with `demo:reset` instead: it replaces only elena@gmail.com and maria@gmail.com, deletes tatiana@gmail.com (signed up live in demos)
(and adds catalog crops that are missing), and never touches other users:

```bash
heroku run bin/rails demo:reset --app soilmate
```

## Later deploys

```bash
git push heroku main
```

Migrations run by themselves (release phase). Watch the logs with `heroku logs --tail --app soilmate-demo`.

## Memory (512 MB on a Basic dyno)

A Basic dyno has 512 MB. Going over it logs `Error R14 (Memory quota exceeded)` and the app slows down
(it starts swapping); far over it, Heroku restarts the dyno.

**What happened (Dec 2026):** Solid Queue ran in its default *fork* mode: besides Puma it started four more
Ruby processes (a supervisor, a dispatcher, a worker and a scheduler), each a full copy of the app. Measured
locally just after boot that's about 285 MB together. Forked processes share memory with Puma at first, but
Ruby slowly rewrites those shared pages, so each copy grows towards its own ~140 MB. After about 2 hours the
dyno logged R14 every 20 seconds.

**The fix:** `solid_queue_mode :async` in `config/puma.rb` runs the dispatcher, worker and scheduler as
threads inside Puma, so there is one Ruby process (about 150 MB after boot, measured the same way). The
worker has 2 threads, and the database pool is 12 (`config/database.yml`) because Puma and the jobs now
share it; `spec/config/solid_queue_in_puma_spec.rb` checks the pool stays big enough.

Trade-offs, in plain words:

- **A slow job can slow the website a little.** Jobs and web requests share one process and Ruby runs one
  thread's Ruby code at a time. Our jobs mostly wait on the network (OpenAI, Open-Meteo), and waiting doesn't
  block, so in practice this is fine for our traffic.
- **A job that crashes the process takes the website down with it** (Heroku restarts the dyno). In fork mode
  only the job's process would die. Rare for normal Ruby errors: those are caught and the job is marked failed.
- **Fewer jobs at the same time** (2 instead of 3). Only matters if many plans are approved at once; the
  others wait in the queue a few seconds. Raise it with the `JOB_THREADS` config var (and `DB_POOL` with it).

**Optional extra, a config var:** `MALLOC_ARENA_MAX=2` stops glibc (the C library that hands out memory)
from keeping many separate memory "arenas" for threads, which can waste a lot of memory in apps with
threads. It's a widely used Heroku setting for Ruby; it can make memory-heavy code very slightly slower.

```bash
heroku config:set MALLOC_ARENA_MAX=2 --app soilmate-demo
```

(jemalloc, a different memory allocator, does the same job even better but needs an extra buildpack; try
it only if R14 comes back.)

**Watching memory.** Heroku's logs only show memory with runtime metrics switched on:

```bash
heroku labs:enable log-runtime-metrics --app soilmate-demo
heroku logs --tail --app soilmate-demo | grep memory_total
```

`sample#memory_total` should stay well under 512MB after a day of uptime. Switch it off again with
`heroku labs:disable log-runtime-metrics --app soilmate-demo`.

## Good to know

- **Photos of spaces disappear on restart.** Heroku's disk is wiped at least once a day, and uploads are stored
  on it (`config.active_storage.service = :local`). For lasting photos, add Cloudinary or S3 to `config/storage.yml`.
- **Eco dynos sleep** after 30 minutes without visits. While asleep the 3am and 4pm jobs don't run; a Basic
  dyno stays awake.
- **Password reset emails** need an email service (e.g. SendGrid or Mailgun) set up in
  `config/environments/production.rb`; without one the emails aren't sent.
- The seeds and `demo:reset` create the demo users (elena@gmail.com, maria@gmail.com) with a known
  password (`Soilmate123!`). Fine for a demo, not for real users.
