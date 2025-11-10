# Deploying Argotly to Heroku

This document lists the minimal steps to deploy the app to Heroku and recommended environment settings.

Prerequisites
- Heroku CLI installed and logged in.
- A Heroku app created (heroku create <app-name>) or use `heroku create`.

Important notes
- The app uses PostgreSQL in production (`pg` gem). Provision a Heroku Postgres add-on.
- Make sure `RAILS_MASTER_KEY` (or `heroku config:set RAILS_MASTER_KEY=$(cat config/master.key)`) is set so Rails can read credentials during boot.
- Set `RAILS_SERVE_STATIC_FILES=true` and `RAILS_LOG_TO_STDOUT=true` on Heroku to let Rails serve compiled assets and log to stdout.

Steps
1. Commit your changes and push to your git remote that Heroku will use (e.g., `git push heroku eb/oauth-flow:main` or merge branch to `main` and push).
2. Provision Postgres:
   heroku addons:create heroku-postgresql:hobby-dev --app <your-app-name>

3. Set the master key (if you're using credentials.yml.enc):
   heroku config:set RAILS_MASTER_KEY=$(cat config/master.key) --app <your-app-name>

4. Ensure these env vars (helpful defaults):
   heroku config:set RAILS_SERVE_STATIC_FILES=true RAILS_LOG_TO_STDOUT=true --app <your-app-name>

5. Deploy (push). Heroku will run `bundle install` and `rails assets:precompile` during build.

6. Run migrations:
   heroku run rails db:migrate --app <your-app-name>

7. (Optional) If you use ActiveStorage in production, use an external service (S3). Configure `config/storage.yml` and set appropriate credentials in Heroku config vars.

Troubleshooting checklist
- If builds fail due to an old gem (e.g., `rails_12factor`), remove it (already removed in this repo).
- If assets are missing, confirm `config.assets.compile` is false and assets precompile during build.
- If secrets/credentials missing, ensure `RAILS_MASTER_KEY` is set.

That's it — after `git push heroku` and `heroku run rails db:migrate`, the app should boot on Heroku.
