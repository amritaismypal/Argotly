# Deploying Argotly to Heroku

This document lists the minimal steps to deploy the app to Heroku and recommended environment settings.

Prerequisites
- Heroku CLI installed and logged in.
- A Heroku app created (heroku create <app-name>) or use `heroku create`.

Important notes
- The app uses PostgreSQL in production (`pg` gem). Provision a Heroku Postgres add-on.
- Make sure `RAILS_MASTER_KEY` (or `heroku config:set RAILS_MASTER_KEY=$(cat config/master.key)`) is set so Rails can read credentials during boot.
- Set `RAILS_SERVE_STATIC_FILES=true` and `RAILS_LOG_TO_STDOUT=true` on Heroku to let Rails serve compiled assets and log to stdout.
- This repository includes a `CanonicalHost` middleware that will redirect non-canonical/dyno-specific hosts to the host declared in `APP_HOST`. Set `APP_HOST` appropriately for your deployment (details below).

Quick deploy checklist
1. Commit your changes and push to the git remote that Heroku will use (e.g., `git push heroku eb/oauth-flow:main` or merge branch to `main` and push).
2. Provision Postgres:
   ```bash
   heroku addons:create heroku-postgresql:hobby-dev --app <your-app-name>
   ```

3. Set the master key (if you're using credentials.yml.enc):
   ```bash
   heroku config:set RAILS_MASTER_KEY=$(cat config/master.key) --app <your-app-name>
   ```

4. Ensure these env vars (helpful defaults):
   ```bash
   heroku config:set RAILS_SERVE_STATIC_FILES=true RAILS_LOG_TO_STDOUT=true --app <your-app-name>
   ```

5. Deploy (push). Heroku will run `bundle install` and `rails assets:precompile` during build.

6. Run migrations:
   ```bash
   heroku run rails db:migrate --app <your-app-name>
   ```

7. (Optional) If you use ActiveStorage in production, use an external service (S3). Configure `config/storage.yml` and set credentials in Heroku config vars.

Handling OAuth (Google) and dyno-specific hosts — important

Heroku sometimes routes traffic through dyno-specific subdomains like:

```
peaceful-gorge-71255-a099d38c9817.herokuapp.com
```

If Google redirects back to a dyno-specific host while your app expects a different canonical host, the OAuth `state` cookie will not match and Google will return a CSRF error. The fastest way to get OAuth working is to make the app and Google use the same exact host for the callback.

Recommended short-term fix (fastest):

1. Inspect the Heroku domain for your app:
   ```bash
   heroku domains --app <your-app-name>
   ```
   Use the domain listed there (it may include a dyno suffix). Copy that exact host.

2. In the Google Cloud Console (APIs & Services → Credentials → OAuth 2.0 Client ID):
   - Add the exact redirect URI that Google should use, for example:
     ```text
     https://peaceful-gorge-71255-a099d38c9817.herokuapp.com/auth/google_oauth2/callback
     ```

3. Set `APP_HOST` on Heroku to the exact URL (including https) that you registered with Google. Example:
   ```bash
   heroku config:set APP_HOST=https://peaceful-gorge-71255-a099d38c9817.herokuapp.com --app <your-app-name>
   ```

4. (Optional but recommended) Stabilize Puma/dyno memory by lowering concurrency:
   ```bash
   heroku config:set WEB_CONCURRENCY=1 --app <your-app-name>
   ```

5. Restart dynos:
   ```bash
   heroku ps:restart --app <your-app-name>
   ```

6. Delete cookies in your browser for the host you tested, then re-run the sign-in.

Why this works
- The app contains a `CanonicalHost` middleware which will redirect non-canonical/dyno hosts to `APP_HOST` (when `APP_HOST` is set). Setting `APP_HOST` to the exact domain you registered with Google ensures the OAuth redirect and session cookie are tied to the same host.

Long-term / canonical approach
- If you prefer a stable, prettier hostname (for example, `peaceful-gorge-71255.herokuapp.com` without the dyno infix), create or claim that Heroku app name (it must be globally unique) or map a custom domain you control to the Heroku app. Then register that exact callback URL with Google and set `APP_HOST` to that domain.

Diagnostics & troubleshooting
- Tail logs while reproducing the login flow:
  ```bash
  heroku logs --tail --app <your-app-name>
  ```
  Watch for lines like `OmniAuth callback received. auth present? true` and any `csrf_detected` errors.

- If you see `csrf_detected` errors, it's almost always due to mismatched host/cookie during the OAuth flow. Clear browser cookies, confirm Google redirect URI exactly matches the callback host, and ensure `APP_HOST` is set correctly.

- If you see `Error R12 (Exit timeout)` or frequent restarts, lower `WEB_CONCURRENCY` and ensure the dyno size has enough memory, or upgrade your dyno plan.

Environment variables you should set on Heroku (summary)
- `APP_HOST` — the full canonical host (including https) the app should use for URL generation (set to the exact domain you registered with Google).
- `HEROKU_APP_NAME` — optional; the app uses it as a fallback to build a herokuapp URL in the OmniAuth initializer.
- `GOOGLE_CLIENT_ID` and `GOOGLE_CLIENT_SECRET` — convenient for Heroku; the app will read these before falling back to `credentials.yml.enc`.
- `RAILS_MASTER_KEY` — if you use Rails encrypted credentials.
- `RAILS_SERVE_STATIC_FILES=true RAILS_LOG_TO_STDOUT=true` — recommended defaults.
- `WEB_CONCURRENCY=1` — helpful on small dynos to avoid memory pressure and restarts.

That's it — after registering the exact redirect in Google, setting `APP_HOST` to the same URL, restarting dynos, and clearing cookies, the OAuth flow should complete and the session will persist.
