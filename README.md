# Jesper Jeansson's blog

[![Build and deploy blog](https://github.com/JesperJ/mysite/actions/workflows/deploy.yml/badge.svg)](https://github.com/JesperJ/mysite/actions/workflows/deploy.yml)

A Hugo site on the [Hextra](https://github.com/imfing/hextra) theme. Dated posts
in `content/blog/` appear as the stream on the front page. A `content/docs/`
section exists but is switched off — see "The docs section" below.

## Writing

```bash
nix develop        # hugo 0.170.1
hugo server        # http://localhost:1313
```

Open **`content/`** as the Obsidian vault — not the repo root — so the file tree
shows posts and nothing else.

The filename becomes the URL, so name the file what you want the URL to be.
Spaces and `å ä ö` are folded for you (`Kö och tråd.md` → `/blog/ko-och-trad/`),
because `removePathAccents` is set in `hugo.yaml`.

Two edges to that folding: it only strips combining marks, so `ø æ œ ß` survive
and percent-encode in URLs; and two filenames differing only by diacritics
(`Kö och tråd.md` and `Ko och trad.md`) collapse to the same URL, at which point
Hugo exits 0 and one of them is simply unreachable.

```toml
+++
title = "Nix flakes for a home lab you can rebuild in an afternoon"
description = "One line, shown in listings and the feed"
date = 2026-12-02
tags = ["nix", "homelab"]
+++
```

Everything is in English. There is no per-post language field.

**`date` is required.** Without it the post still builds and still appears — but
it sorts to the bottom of the stream and its listing entry renders with no date
at all, silently, while its neighbours show one.

**`description` is worth writing.** Without it Hugo generates the meta
description from the first lines of the body, so whatever is there goes to
search engines verbatim.

Set `draft = true` to keep a post out of the front page, `/blog/`, the feed and
the sitemap until you're ready. To preview one locally, run `hugo server -D`.

### Obsidian syntax does not work here

Hugo does not understand Obsidian's wikilinks. `[[Some Note]]` and
`![[image.png]]` are passed through as **literal text**, and `hugo` still exits
0 — a broken post ships green. If the post also has no `description`, the raw
`[[Some Note]]` lands in its `<meta name="description">` and goes to search
engines too.

| Instead of | Write |
|---|---|
| `[[Some Note]]` | `[Some Note]({{< relref "/blog/some-note" >}})` |
| `![[image.png]]` | `![alt text](/img/image.png)` |

**Use `relref` for links to your own pages.** It is the only internal link form
Hugo checks: a typo in `{{< relref "/blog/typo" >}}` **fails the build**, while a
typo in a plain `/blog/typo/` link ships a dead link with a green badge. Both
render to the same URL.

Images go in `static/img/` and are referenced as `/img/<file>`. Image paths are
checked by nothing in either form — a missing image is silent, so look at the
page in `hugo server` before pushing.

**Name image files ASCII with no spaces.** Unlike post filenames, `static/`
names are published verbatim — no folding, no slugifying — so a screenshot
saved as `Skärmbild 2026-12-10 kl. 14.33.png` breaks its own Markdown link.

And note that `content/` is the vault root: anything non-hidden you drop in
there becomes a public URL. Hugo skips dot-directories (`.trash/`, `.obsidian/`)
and nothing else.

## The docs section

`content/docs/` is for explanations that stay true, as opposed to the dated
stream — sidebar navigation and a table of contents, which is what Hextra is
best at.

**It is currently switched off.** `content/docs/_index.md` carries a `build:`
block with `render: never` and `list: never`, so the pages exist on disk but are
absent from the site, the sitemap and the search index. To turn it on: delete
that block and add the entry back to `menu.main` in `hugo.yaml`.

A docs page is a post minus `date`, plus `weight` for sidebar order.

## The theme

Hextra is a git submodule pinned to `v0.13.0`. Three of its files are copied
into this repo and changed by exactly one line each:

| Copy | What the one line does |
|---|---|
| `layouts/home.html` | lists the blog section, so the stream is at `/` rather than Hextra's landing page |
| `layouts/_partials/navbar-title.html` | lets `params.navbar.title` show a short mark in the navbar while the feed and tabs keep the full site title |
| `assets/json/search-data.json` | appends each page's tags to its search entry, so topics are findable |

**When you bump the submodule, re-diff all three.** Hugo silently prefers a
local copy over the theme's, so a stale one breaks the page with no error:

```bash
# home.html was copied from blog/list.html, not from the theme's own home.html
diff themes/hextra/layouts/blog/list.html              layouts/home.html
diff themes/hextra/layouts/_partials/navbar-title.html layouts/_partials/navbar-title.html
diff themes/hextra/assets/json/search-data.json        assets/json/search-data.json
```

Each should show only its provenance comment and that one line.

Two further files are **not** copies and need no re-diffing:
`layouts/_partials/custom/head-end.html` (Hextra's own extension hook, carrying
the RSS autodiscovery link and the tag-row spacing) and `layouts/robots.txt`
(an override of a Hugo internal template, not a Hextra one).

## The domain

The site is configured for **jjesper.com**, in exactly two files — `baseURL` in
`hugo.yaml` and `static/CNAME`. To change it:

```bash
sed -i 's/jjesper\.com/<new domain>/' hugo.yaml static/CNAME
```

`GO-LIVE.md` records the DNS records and Pages settings used to put the site
live, including the two things that are easy to get wrong: Cloudflare records
must be DNS-only, and the Actions build type ignores `static/CNAME` for domain
configuration.
