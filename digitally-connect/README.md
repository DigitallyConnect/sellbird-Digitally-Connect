# Sellbird for Digitally Connect — setup state and what's left

## What Sellbird is

An open-source outreach platform. Every 15 minutes it finds businesses matching
your target profile, reads their website and Google listing, finds the owner,
verifies their email address, writes each one a personal cold email, and handles
the replies. Nothing sends without your approval. It runs on your Claude plan,
so the writing costs nothing extra.

Repo: https://github.com/DigitallyConnect/sellbird-digitally-connect

## Done (in the cloud session)

- Installed into a virtualenv; `sellbird` CLI works
- Test suite run: **4,019 passed**, 2 failed (both only because `persona.email`
  is still blank — they pass once it's filled in)
- **26 free signals confirmed** — the free ones. These are what make this tool
  fit an agency: `NO_WEBSITE`, `INCUMBENT_AGENCY` (do they already have an
  agency), `RUNNING_META_ADS`, `RUNNING_GOOGLE_ADS`, `NO_ONLINE_BOOKING`,
  `NO_SCHEMA_MARKUP`, `BLOG_STALE`, `SITE_PAGE_COUNT`, `REVIEW_COUNT`,
  `UNCLAIMED_LISTING`, `TECH_STACK`, `LIKELY_OWNER` and more. The three that
  cost credits (`SERP_RANK`, `MAPS_RANK`, `EMAIL_STATUS`) are left off.
- `sellbird.local.yaml` written — Digitally Connect's services, ICP, send
  limits, office-hours sending in the recipient's own timezone, approval gate on
- `skills/product_knowledge.md` — what we sell, who we're for, what we can and
  cannot claim
- `skills/email_rules.md` — the writing rules: under 75 words, one real
  observation, one free useful thing, no invented results, no fake
  testimonials, no agency-spam vocabulary
- City coordinates pinned so discovery needs no geocoding lookup

## Why it can't run from the cloud session

Sellbird is built to run on your own machine, and three things need it:

1. **Network.** This container only reaches package registries and GitHub.
   OpenStreetMap, Google, Gmail and the email verifiers are all refused.
2. **Gmail sign-in.** `sellbird gmail auth` opens a browser on your machine.
3. **The dashboard.** It serves on `127.0.0.1:5555` — your browser, your machine.

The container is also wiped when the session ends, so prospects stored here
would vanish.

## Run it on your machine

```bash
git clone https://github.com/DigitallyConnect/sellbird-digitally-connect
```

```bash
cd sellbird-digitally-connect && python3 -m venv .venv && source .venv/bin/activate && pip install -e .
```

Then copy `digitally-connect/` from the repo over the real filenames:

```bash
cp digitally-connect/sellbird-config.yaml sellbird.local.yaml && cp digitally-connect/email_rules.md skills/ && cp digitally-connect/product_knowledge.md skills/ && cp .env.example .env
```

Fill in the blanks marked `NEEDED` in `sellbird.local.yaml`, add your keys to
`.env`, then:

```bash
sellbird gmail auth
```

```bash
sellbird discover --estimate
```

```bash
sellbird dashboard
```

## The accounts you need

| For | Service | Free tier | Required? |
|---|---|---|---|
| Sending + reading replies | Gmail / Google Workspace | — | **Yes** |
| Verifying addresses | Reoon | 600/month | **Yes** — without it every address is a "guess" and never sends |
| Verifying catch-all domains | ZeroBounce | 100/month | Recommended |
| Learning email patterns | Hunter.io | 25 domain searches/month | Recommended |
| Finding businesses | OpenStreetMap | unlimited | Free default, thin coverage |
| Finding businesses properly | DataForSEO Business Listings | $1 credit | Recommended — $0.372 per 1,000 businesses |
| Search / rank signals | Serper.dev | 2,500 queries | Optional |
| Mailbox warmup | TrulyInbox | — | Recommended before any volume |

## Important: do not send from your main Gmail

Cold email from `digitalsolutionsprovider1@gmail.com` risks the account you run
the business from, and a plain `@gmail.com` address lands in spam for cold
outreach anyway. Buy a second domain close to your main one, set up SPF, DKIM
and DMARC, warm it for two weeks, and send from there. Your main address stays
for real clients.

## Still needed from you

See the questions in the session. The short list:

1. The sending identity: name, mailbox, and the domain it sends from
2. Your ICP: which countries and cities, and which kinds of business
3. **The offer** — the one free useful thing each first email gives away. This
   decides your reply rate more than anything else.
4. Pricing, booking link, who takes the call
5. A postal address (US CAN-SPAM requires one in every cold email)
6. Your timezone (I guessed Asia/Karachi)
