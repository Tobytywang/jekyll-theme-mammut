# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

A fork of the **Chirpy Jekyll theme** (v7.3.1, upstream `cotes2020/jekyll-theme-chirpy`) that also serves as a runnable demo/blog site. The repo plays two roles at once:

- **Theme source**: `_includes/`, `_layouts/`, `_sass/`, `_data/`, `_plugins/` are the theme's template/asset code, packaged as the `jekyll-theme-chirpy` RubyGem.
- **Test site**: `_config.yml`, `_posts/`, `_tabs/`, `assets/` form a complete site (the Chirpy demo posts) used to build and test the theme.

Keep upstream naming intact: the gem, `package.json` name, and `theme: jekyll-theme-chirpy` in `_config.yml` all still say "chirpy" even though this directory is named `jekyll-theme-mammut`. Follow upstream Chirpy conventions (conventional commits, release flow, wiki) rather than renaming anything.

## Commands

Ruby (3.1+) and Node (LTS) are both required — the theme is a hybrid of a Jekyll/Ruby theme and an npm front-end build.

```sh
bundle install                      # Ruby gems (Gemfile + gemspec)
npm i                               # Node deps
npm run build                       # Regenerate gitignored CSS/JS assets (see below)
bash tools/run.sh                   # bundle exec jekyll serve -l at 127.0.0.1
bash tools/run.sh -p                # ... in production mode
npm run watch:js                    # Rollup watch on _javascript
npm run lint:js                     # ESLint (flat config: eslint.config.js)
npm run lint:scss                   # Stylelint on _sass/**/*.scss
npm run lint:fix:scss               # Stylelint --fix
npm test                            # lint:js + lint:scss
bash tools/test.sh                  # production build + htmlproofer link check (what CI runs)
```

Notes:
- `npm run build` is required before serving; the assets it generates are gitignored but loaded at runtime.
- `tools/test.sh` builds to `_site` under `JEKYLL_ENV=production` then runs `htmlproofer` (external links disabled).
- Commit messages must follow **Conventional Commits** (`feat:`, `fix:`, `docs:`, `style:`, `ci:` …) — enforced by commitlint via Husky; the git history follows this strictly.

## Generated assets (gitignored, required at runtime)

Three things are produced, not committed, but are needed for the site to render:

- `assets/js/dist/*.min.js` — Rollup bundles of `_javascript/*.js` (entry points: `commons`, `home`, `categories`, `page`, `post`, `misc`, `theme`, plus PWA `app`/`sw`). Config: `rollup.config.js`. PWA bundles get Jekyll front matter injected (`permalink: /:basename`) so Jekyll processes them; the rest are plain IIFEs.
- `_sass/vendors/_bootstrap.scss` — Bootstrap CSS pruned by PurgeCSS (`purgecss.js`, which scans `_includes`, `_layouts`, `_javascript`). Keep the PurgeCSS `safelist` in sync if you add classes that only appear via JS.
- `assets/lib/` — a **git submodule** (`cotes2020/chirpy-static-assets`) providing self-hosted copies of third-party libs. Initialize with `git submodule update --init` only if you use self-hosted assets; it is normally left empty.

`tools/release.sh` force-adds `_sass/vendors` and `assets/js/dist` when packaging the gem. Do not commit these generated dirs yourself.

## CSS pipeline

`assets/css/jekyll-theme-chirpy.scss` is the single stylesheet. It `@use`s **`main.bundle`** (adds `vendors/bootstrap`) when `jekyll.environment == 'production'`, otherwise plain **`main`**. In development, Bootstrap is instead loaded from a CDN in `_includes/head.html`, so the purged Bootstrap file is only exercised by production builds.

Sass is organized under `_sass/` by `abstracts` (variables/mixins/placeholders/breakpoints), `base`, `components`, `layout`, `pages`, `themes` (light/dark). Colors use CSS variables defined in `themes/_light.scss` / `themes/_dark.scss`.

## Third-party asset routing (`_data/origin/`)

All external CSS/JS (tocbot, mermaid, dayjs, Font Awesome, simple-jekyll-search, GLightbox, MathJax, web fonts) are resolved through two parallel YAML files that `_includes` select between:

- `_data/origin/cors.yml` — CDN (jsDelivr) URLs, the default.
- `_data/origin/basic.yml` — self-hosted paths under `assets/lib/`.

`_includes/origin-type.html` sets `type` to `basic` only when `site.assets.self_host` is enabled for the current environment. The bundled `origin`-keyed lookups in `head.html` and `js-selector.html` read `site.data.origin[type].<lib>`. CDN URLs are collapsed into one request by `_includes/jsdelivr-combine.html`.

## Page → JS bundle & library selection

`_includes/js-selector.html` decides per page which built bundle and which third-party libs to load:

- Layout `home`/`categories`/`post`/`page` → its own `*.min.js`; `archives`/`category`/`tag` → `misc.min.js`; everything else → `commons.min.js`.
- Libs are added conditionally from front matter / content: dayjs (locale from `lang`) on date-bearing layouts, tocbot when `site.toc && page.toc` and the content has headings, mermaid when `page.mermaid`, GLightbox + lazy-polyfill on `page`/`post`, etc. When adding a JS module, register the bundle in `js-selector.html` and the entry in `rollup.config.js`.

## Media URL resolution

`_includes/media-url.html` is the canonical way to build media URLs: it prefixes `page.media_subpath`, then `site.cdn`, then handles baseurl/absolute. Use it (not raw `absolute_url`) whenever outputting a post image/audio/video/OG-image path. Custom `src: http(s)://` or `//` URLs pass through untouched.

## Localization

UI strings live in `_data/locales/<lang>.yml` (~35 languages); `_includes/lang.html` resolves `lang` from `page.lang` → `site.alt_lang` → `site.lang`. Most sidebar/footer/panel includes are rendered `include_cached` keyed on `lang`. Add a UI string in every locale file it touches, or keep English as the fallback.

## Layout composition

`_layouts/default.html` is the skeleton. Each layout declares which optional `_includes` render in the right-hand "panel" and bottom "tail" columns via front matter lists (`panel_includes`, `tail_includes`, `script_includes`, `refactor`). Post/page content is post-processed by `_includes/refactor-content.html` (wraps headings for the TOC, promotes images, etc.).

## Release flow (upstream only)

Not needed for day-to-day work. Releasing is automated via semantic-release on `package.json` (branch `production`), calling `tools/release.sh`, which bumps the version in the gemspec, regenerates assets, builds and pushes the gem, and merges back to `master`.
