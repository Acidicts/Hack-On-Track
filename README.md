# Hack-On-Track
The platform for [Hack Club](https://hackclub.com) Hack-On-Track, a software YSWS: teens learn to make ruby on rails projects, ship the project for review, earn tickets, spend tickets on many prizes in the shop such as hosting, and repeat.

Built from [My Ruby Template](https://github.com/Acidicts/Coder-ROR/tree/ruby-4.0.10) Ruby 4.0.10, Rails 8.1, PostgreSQL, Solid Queue.

## Running

### Environment variables

Copy `.env.example` to `.env` and fill it in.

| Variable                  | Type / value                                      | Required |
| ------------------------- | ------------------------------------------------- | -------- |
| `POSTGRES_URL`            | PostgreSQL URL (`DATABASE_URL` also works)        | Yes      |
| `REDIS_URL`               | Redis URL (used for caching)                      | Yes      |
| `ALLOWED_HOSTS`           | App hostname(s), comma separated                  | Yes      |
| `HACKCLUB_AUTH_CLIENT_ID` | Hack Club Auth client ID                          | Yes      |
| `HACKCLUB_AUTH_SECRET`    | Hack Club Auth client secret                      | Yes      |
| `HACKATIME_CLIENT_ID`     | Hackatime client ID                               | Yes      |
| `HACKATIME_SECRET`        | Hackatime client secret                           | Yes      |
| `RUNNING`                 | `true` or `false`. Sign-in only works when `true` | Yes      |
| `SLACK_BOT_OAUTH_TOKEN`   | Slack bot OAuth token (profile pictures, channel invites) | Yes      |
| `SLACK_CHANNEL_ID`        | Slack channel invited referrals are added to      | No       |
| `MISSION_CONTROL_HTTP_BASIC_AUTH_USER` / `_PASSWORD` | Basic auth for the jobs dashboard | No |
| `R2_ACCESS_KEY_ID` | R2 API token access key ID (Object Read & Write) | Yes in production |
| `R2_SECRET_ACCESS_KEY` | R2 API token secret | Yes in production |
| `R2_DEFAULT_REGION` | R2 region, normally `auto` | Yes in production |
| `R2_BUCKET` | R2 bucket name | Yes in production |
| `R2_ENDPOINT_URL_S3` | R2 S3 endpoint (`https://<account-id>.r2.cloudflarestorage.com`) | Yes in production |
| `PORT`                    | Server port, defaults to `3000`                   | No       |
| `RAILS_LOG_LEVEL`         | Production log level, defaults to `info`          | No       |

When you create the OAuth apps, set the redirect URLs to:

- Hack Club Auth: `https://<your-host>/hackclub/callback`
- Hackatime: `https://<your-host>/hackatime/callback`

### Running locally

Needs Ruby (see `.ruby-version`), PostgreSQL and Redis. If you have Docker,
the easiest way to get the last two is:

```sh
docker run -d --name hot-db -e POSTGRES_PASSWORD=postgres -e POSTGRES_DB=hack_on_track_development -p 5432:5432 postgres:17
docker run -d --name hot-redis -p 6379:6379 redis:7-alpine
```

Then:

1. Copy `.env.example` to `.env` and fill in the values above.
2. Run `bin/setup`. It installs gems, prepares the database and starts the server.
3. Open http://localhost:3000.

To start the server again later, run `bin/dev`.

### Deploying

The app is built to deploy with Railpack (see `railpack.json`). Provide
PostgreSQL and Redis, set the environment variables above, set
`RAILS_ENV=production`, and run `bin/rails db:prepare` before the first start.
Production also requires the five `R2_*` variables so screenshots are stored in
Cloudflare R2 instead of the container disk.


## Credits
DaFonts [MatchaSquishy](https://www.dafont.com/)