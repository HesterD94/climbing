# Climbing Progression Dashboard

A personal climbing log and public, read-only dashboard. The site is static and
hosted with GitHub Pages; send data is stored in your own Supabase project.

## Features

- Sign in to the admin dashboard with Supabase Auth.
- Add, edit, and delete sends in your private Supabase table.
- View a public, read-only dashboard and send log.
- Import sends from CSV, including indoor/outdoor environment.
- Filter the send log and its filtered grade pyramid by multiple ascent types,
  climbing styles, environments, and years, plus an inclusive grade range.
  Search supports free-text terms, quoted phrases, `AND`, `OR`, and exclusions
  with `-`; use `crag:` or `route:` to limit a search term to one field.
- View summary tiles for valid sends, current level, hardest recent send,
  its numeric score, yearly goal progress, and logged sends graded 7a or harder.
- Set a yearly target for sends graded 7a or harder.
- View an overall progression line and a flash/on-sight progression line,
  valid-sends-by-grade chart, and a grade pyramid that updates with send-log
  filters.
- Use a responsive send log that is readable on mobile screens.

### Scoring and dashboard calculations

- Supported French grades run from 5a through 9c+, with six grade steps per
  number grade. The base score is `500 + (grade index × 100 / 6)`, starting
  with 5a at index zero.
- Redpoint (`RP`) gets the base score; flash (`FL`) adds 10 points; on-sight
  (`OS`) adds 15 points.
- A send is valid for 180 days. Current level is the mean score of the top ten
  valid sends; missing slots are filled with the 5a baseline score (500).
- The flash/on-sight progression line uses the top five valid `FL` and `OS`
  sends, also filling missing slots with the 5a baseline.
- The yearly goal counts sends graded 7a or harder in the current calendar
  year. The all-time hard-send count and the main grade pyramid also use 7a or
  harder.
- The grade pyramid splits sends by ascent type and climbing style. It reflects
  the current send-log search and filters, and its grade axis spans the
  recognised grades in the matching sends.
- Send-log filters affect the send log and filtered pyramid, not the headline
  tiles or progression and valid-sends charts.

## Quick start

You need a GitHub account and a Supabase account. This setup creates a new,
separate Supabase database for your dashboard.

### 1. Create your GitHub repository

Create an empty GitHub repository for the dashboard. For free GitHub Pages and
easy sharing, make it public. Do not initialize it with a README or other files.
To make it available as a template for others later, enable
**Settings → General → Template repository** after the files have been pushed.

This local folder already has an initial commit. From this folder, connect it
to the empty GitHub repository and push:

```sh
git remote add origin https://github.com/YOUR-USERNAME/YOUR-REPOSITORY.git
git push -u origin main
```

The included GitHub Actions workflow deploys the site on pushes to `main`.
In the new repository, open **Settings → Pages** and set the build and
deployment source to **GitHub Actions**.

The dashboard URL is usually
`https://YOUR-USERNAME.github.io/YOUR-REPOSITORY/`. For a repository named
`YOUR-USERNAME.github.io`, it is `https://YOUR-USERNAME.github.io/`.

### 2. Create and configure Supabase

1. Create a Supabase project.
2. In **SQL Editor**, run the entire `supabase-schema.sql` file once.
   This is for a new project; do not rerun it as an update on an existing
   dashboard database.
3. In **Authentication → Users**, create your own user.
4. Disable public email sign-ups after creating your user. Only you should be
   able to sign in and edit your log.
5. In **Authentication → URL Configuration**, set the Site URL to your
   dashboard URL from step 1. Add that same URL to the allowed redirect URLs.
6. In **Project Settings → API**, copy the Project URL and the publishable
   key (or legacy anon key). Put them in `assets/config.js`, replacing both
   `PASTE_...` placeholders.

Never put a Supabase `service_role` key in this website. The publishable/anon
key is intended for browser use; the database policies restrict editing to
signed-in users.

### 3. Verify your deployment

Wait for the GitHub Actions deployment to finish, then open the dashboard URL
and `/admin.html`. The public page should load without signing in; the admin
page should allow your Supabase user to sign in. Add a test send, confirm it
appears in both pages, then delete it if you do not want to keep it.

### 4. Import your log

Use the **Download CSV template** link on the admin page, fill it in, then use
**Import CSV**. Required headers and values:

```text
gym_crag,sent_on,route,grade,ascent_type,style,environment
```

- `sent_on`: `YYYY-MM-DD`
- `grade`: French climbing grade from 5a through 9c+
- `ascent_type`: `RP` (redpoint), `FL` (flash), or `OS` (on-sight)
- `style`: `TR` (top rope) or `LD` (lead)
- `environment`: `indoor` for gym routes or `outdoor` for natural rock
- `gym_crag`: gym or crag name

Leave `route` blank if you do not know the route name.

## Public data and privacy

The public dashboard intentionally displays every logged send's date,
gym/crag, route, grade, ascent type, climbing style, and environment to anyone.
Do not use it for data you want to keep private. The public view does not expose
the associated Supabase user ID. Your email and password are managed by
Supabase and should not be added to this repository.

## Updating an existing database

For an existing tracker database that does not yet have the `environment`
column, update the exact gym/crag names in
`supabase-environment-migration.sql` before running it. It labels those
locations as indoor and other existing locations as outdoor, then updates the
public sends view. Do not run `supabase-schema.sql` as an update on an existing
database.

## Troubleshooting

- **“Setup needed” message:** check that `assets/config.js` contains your
  project's URL and publishable/anon key, and that the key no longer begins
  with `PASTE`.
- **Page not found:** check that the Pages deployment completed and that you
  opened the URL for the correct repository.
- **Admin sign-in or redirect trouble:** confirm the user exists in Supabase
  and that the dashboard URL is in Supabase's URL Configuration.
- **Database permission error:** confirm that `supabase-schema.sql` ran
  successfully in this project's SQL Editor.
- **CSV import rejected:** use the provided template, keep the exact headers,
  use the listed values, and use ISO dates (`YYYY-MM-DD`).
