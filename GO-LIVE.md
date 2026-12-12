# Go live

Everything up to this point is local. **Step 2 onward creates public state under
your GitHub account** — that's why the build stopped here rather than doing it
for you.

Your 2021 blog at <https://jesperj.github.io/> is **not touched by any of this**.
It keeps serving. Nothing below renames, force-pushes to, or deletes that repo.

You need one thing before you start: **the real domain.**

---

### 1. Register the domain and set up DNS — before you push

The site is already configured for **jjesper.com** (`hugo.yaml` and
`static/CNAME`). Register it, then put the DNS records from step 6 in place
**now**.

Do DNS first because `static/CNAME` becomes the repo's custom domain the moment
the first deploy succeeds. If DNS is not ready at that point, the site is
reachable at no working URL while the badge reports success — a green build and
a dead site look identical from the Actions tab.

If you registered a different domain, change it in both files first:

```bash
sed -i 's/jjesper\.se/<new domain>/' hugo.yaml static/CNAME
git commit -am "chore: set the domain"
```

### 2. Create the repository

```bash
gh repo create JesperJ/mysite --public --source=. --remote=origin
```

**Keep the name `mysite`.** The status badge in `README.md` hardcodes
`JesperJ/mysite`; a different name means editing that URL too, or the badge
shows a 404 image forever.

Public is deliberate — the source of a build-trail blog is part of the trail,
and GitHub Pages on a private repo needs a paid plan.

### 3. Turn Pages on — before you push

Settings → Pages → **Source = GitHub Actions**.

Do this *before* the first push, not after. `actions/deploy-pages` cannot create
a deployment while Pages is unconfigured, so a push now would build fine and then
fail in the deploy job — and your badge would read **failing** on day one for a
site that was never broken.

### 4. Push

```bash
git push -u origin main
```

The push includes the Hextra submodule pointer; the workflow checks out submodules,
so CI resolves it from GitHub.

Actions tab → the "Build and deploy blog" run should go green. If it's the only
thing you ever check, check this.

A green run means the *build* worked. The site is reachable once DNS resolves —
if you skipped the note in step 1, that is the gap, not a broken deploy.

If you pushed before step 3 by accident, that run failed for this reason and
nothing is wrong with the site: turn Pages on, then Actions → Build and deploy
blog → **Run workflow**.

### 5. Point the domain at it

Settings → Pages → **Custom domain** = `jjesper.com`, save.

**This step is mandatory, and `static/CNAME` does not do it for you.** With the
GitHub Actions source, the `CNAME` file in the built artifact is ignored for
domain configuration — that only works with the old deploy-from-a-branch build.
Until the domain is set here, the custom domain returns GitHub's "There isn't a
GitHub Pages site here" 404 even though the workflow is green and the site is
serving fine at `jesperj.github.io/<repo>/`.

Equivalent from the CLI:

```bash
gh api -X PUT repos/JesperJ/mysite/pages -f cname=jjesper.com
```

**Then redeploy.** A deployment made *before* the domain was attached is not
bound to it, so the 404 persists until a new one runs:

Actions → Build and deploy blog → **Run workflow** (or `gh workflow run deploy.yml`).

Keep `static/CNAME` anyway: it costs nothing and it is what the old build type
and most other static hosts read.

### 6. DNS, at Cloudflare

Add the zone at Cloudflare (free plan), then change the nameservers at Loopia to
the two Cloudflare assigns. Propagation is usually under an hour.

Then create these records. **The proxy status is not cosmetic** — see below.

| Type | Name | Value | Proxy |
|---|---|---|---|
| A | `@` | `185.199.108.153` | **DNS only** |
| A | `@` | `185.199.109.153` | **DNS only** |
| A | `@` | `185.199.110.153` | **DNS only** |
| A | `@` | `185.199.111.153` | **DNS only** |
| AAAA | `@` | `2606:50c0:8000::153` | **DNS only** |
| AAAA | `@` | `2606:50c0:8001::153` | **DNS only** |
| AAAA | `@` | `2606:50c0:8002::153` | **DNS only** |
| AAAA | `@` | `2606:50c0:8003::153` | **DNS only** |
| CNAME | `www` | `jesperj.github.io` | **DNS only** |

**Grey cloud (DNS only) is required, not preferred.** With the orange cloud on,
Cloudflare terminates TLS itself and GitHub can never complete the Let's Encrypt
challenge for the apex — Settings → Pages sits on "certificate not yet issued"
indefinitely, and the site serves a TLS error that looks exactly like a broken
deploy. Leave it grey.

If you ever do turn the proxy on, after the certificate is issued, set
SSL/TLS mode to **Full (strict)** first. "Flexible" against GitHub Pages
produces an infinite redirect loop.

The AAAA records are optional; without them the site is IPv4-only.

#### Worth doing while you are in there

The domain sends no mail, so say so and stop anyone spoofing it:

| Type | Name | Value |
|---|---|---|
| TXT | `@` | `v=spf1 -all` |
| TXT | `_dmarc` | `v=DMARC1; p=reject; rua=mailto:<your email>` |

DNSSEC is one toggle at Cloudflare, but it also needs the DS record it gives you
entered at Loopia. Do both or neither — a half-finished DNSSEC setup takes the
domain offline for validating resolvers.

#### Later: the lab subdomain

`cloudflared` creates its own `CNAME` to `<uuid>.cfargotunnel.com`, proxied, when
you run `cloudflared tunnel route dns`. Nothing to add by hand, and it does not
interact with any record above.

### 7. HTTPS

Once GitHub reports the certificate issued — minutes to an hour — tick
**Enforce HTTPS** in Settings → Pages. Don't skip it; without it the site serves
plain HTTP.

CLI: `gh api -X PUT repos/JesperJ/mysite/pages -F https_enforced=true`

### 8. Confirm

- The domain loads over HTTPS.
- The badge at the top of `README.md` reads **passing**.
- `https://<domain>/index.xml` lists both posts.

---

## Afterwards

Publishing is `git push`. The badge is how you know it worked — if it's green,
the site is live, and you never need to wonder whether the blog is broken again.

To re-run a deploy without making a commit: Actions → Build and deploy blog →
**Run workflow**.
