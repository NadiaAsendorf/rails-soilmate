# Deploying Soilmate to Heroku

The app is set up for Heroku with **one web dyno and one Postgres database**:

- `Procfile`: the web dyno runs Puma; every deploy runs `bin/rails db:migrate` first (release phase).
- One database (`DATABASE_URL`, given by Heroku Postgres). Solid Queue's tables live in it
  (`db/migrate/*_create_solid_queue_tables.rb`). The cache is in memory (it only keeps the weather for
  30 minutes) and Action Cable uses the `async` adapter (nothing is broadcast yet).
- Background jobs (`config/recurring.yml`: the daily care top-up at 3am and the weather check at 4pm) run
  inside the web dyno when `SOLID_QUEUE_IN_PUMA=true`.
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

## Later deploys

```bash
git push heroku main
```

Migrations run by themselves (release phase). Watch the logs with `heroku logs --tail --app soilmate-demo`.

## Good to know

- **Photos of spaces disappear on restart.** Heroku's disk is wiped at least once a day, and uploads are stored
  on it (`config.active_storage.service = :local`). For lasting photos, add Cloudinary or S3 to `config/storage.yml`.
- **Eco dynos sleep** after 30 minutes without visits. While asleep the 3am and 4pm jobs don't run; a Basic
  dyno stays awake.
- **Password reset emails** need an email service (e.g. SendGrid or Mailgun) set up in
  `config/environments/production.rb`; without one the emails aren't sent.
- The seeds create the demo users (elena@, ana@, bruno@soilmate.com) with a known password. Fine for a demo,
  not for real users.
