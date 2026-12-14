# Sellbird for Digitally Connect

An open-source outreach platform. Every 15 minutes it finds businesses matching
your target profile, reads their website and Google listing, finds the owner,
verifies their email, writes each one a personal cold email, and handles the
replies. **Nothing sends without your approval.** The writing runs on your
Claude plan, so it costs nothing extra.

Repo: https://github.com/DigitallyConnect/sellbird-Digitally-Connect
Branch: `claude/eager-turing-6mzonf`

---

## Configured for you

| Setting | Value |
|---|---|
| Sending from | `digitalsolutionsprovider1@gmail.com` (your main Gmail) |
| Daily send cap | **8** — low on purpose, see the warning below |
| Approval gate | On. Every email waits for your click |
| Markets | Pakistan (Karachi, Lahore, Islamabad) + UAE (Dubai, Abu Dhabi) |
| Targets | Restaurants, beauty salons, gyms, dental clinics, real estate agencies, clothing boutiques |
| Decision makers | Owner, Founder, Managing Director, Marketing Manager |
| The offer | **A free logo concept for their business**, theirs to keep |
| Goal | Get a reply. No calls, no booking link — you deliver and close by hand |
| Sending hours | 09:00–17:00 weekdays, in each recipient's own timezone |
| Quiet hours | 22:00–07:00 Asia/Karachi |
| Sequence | 3 emails, stopping on any reply, booking or opt-out |
| Signals | 26 free ones confirmed. The 3 that cost credits are off |

**Verified:** installed, config loads, and the full test suite passes.

### Why the offer is a logo

Every first email ends by giving away one free, specific thing. A logo concept
costs you minutes with AI tooling, shows the actual quality of your work instead
of describing it, and an owner whose logo came from a template site will nearly
always look. The writing rules forbid offering a call, a discount, an audit or
a deck instead.

### The signals that make this fit an agency

Sellbird collects free, checkable facts about each business, and the writer uses
them: `INCUMBENT_AGENCY` (do they already have an agency), `RUNNING_META_ADS`,
`RUNNING_GOOGLE_ADS`, `NO_WEBSITE`, `NO_ONLINE_BOOKING`, `NO_SCHEMA_MARKUP`,
`BLOG_STALE`, `REVIEW_COUNT`, `UNCLAIMED_LISTING`, `TECH_STACK`, `LIKELY_OWNER`.
So an email can truthfully say "your Google listing has no website on it"
instead of inventing a reason to write.

### What the writing rules forbid

No invented results, percentages, case studies, client names or testimonials.
No claim about a prospect that isn't visible on their own site, listing or ads.
No "I hope this finds you well", no "circle back", no em dashes. Email 1 is
under 75 words. Subject lines are lowercase and 2–5 words.

---

## ⚠️ About sending from your main Gmail

You chose this to start, which is fine for a test, but know the tradeoff:

- A plain `@gmail.com` address has no SPF/DKIM/DMARC of its own, so cold email
  from it lands in spam far more often.
- Volume is what gets accounts limited. **The cap is set to 8 a day. Don't raise
  it on this mailbox.** If replies look good, buy a second domain
  (`digitallyconnect.co` or similar), warm it two weeks, then move and raise it.
- This is the account you run the business from. A restriction would cost you
  more than the campaign is worth.

---

## Running it on your machine

Sellbird can't run in the cloud session: the container only reaches package
registries and GitHub (OpenStreetMap, Google and the email verifiers are all
refused), Gmail sign-in needs a browser on your machine, the dashboard serves on
`127.0.0.1:5555`, and the container is wiped when the session ends.

```bash
git clone -b claude/eager-turing-6mzonf https://github.com/DigitallyConnect/sellbird-Digitally-Connect sellbird
```

```bash
cd sellbird && bash digitally-connect/bootstrap.sh
```

That makes the virtualenv, installs Sellbird, puts this config in place,
confirms the free signals, and tells you exactly what is still missing. It is
safe to re-run: it never overwrites a file you have edited, including `.env`.

Fill in the two `NEEDED` blanks in `sellbird.local.yaml` (see below), put your
keys in `.env`, then:

```bash
sellbird gmail auth
```

```bash
sellbird signals --confirm free
```

```bash
sellbird discover --estimate
```

```bash
sellbird dashboard
```

The dashboard prints a private link. Open it, review the first drafts under
**Outbound → Waiting for you**, and approve them one at a time. When you're
happy with how it writes:

```bash
sellbird run
```

---

## Still needed from you

Two blanks in `sellbird.local.yaml`:

1. **`persona.name`** — your real first and last name. This is the last blocker.
   Cold email signed "Digitally Connect" reads as spam; it needs a person.
2. **`compliance.postal_address`** — a street address, PO box or virtual
   mailbox. You're targeting PK and UAE so US CAN-SPAM doesn't bind you, but
   Sellbird warns without one and having one lifts reply rates.

Optional, whenever you like: `product.offer.primary` — your paid pricing, used
only once someone asks what things cost.

## Finding businesses: what actually works

Tested on 2026-12-14. Two findings, worth knowing before you spend anything.

**1. The free source does not cover most of your targets.** OpenStreetMap maps
premises and has a fixed category list: restaurant, cafe, dentist, clinic,
pharmacy, supermarket, bakery, clothing store, and trades (plumber,
electrician, roofer, contractor, HVAC, landscaper, lawyer, accountant). It has
**no category at all** for beauty salon, gym, fitness studio, real estate
agency or boutique. Of the six industries in the config, only Restaurant and
Dental Clinic can be found for free.

**2. Overpass, the free source's API, was down when tested.** The main endpoint
reset the connection; the kumi.systems mirror returned a server fault
(`open64: No such file or directory /opt/osm/db/`), meaning its database was
not mounted. Both are outside our control and may well have recovered since.
Re-run `sellbird discover` to check.

**What this means.** For salons, gyms, boutiques and real estate agencies in
Karachi, Lahore and Dubai, use **DataForSEO Business Listings**. It gives phone,
domain, rating, whether the listing is claimed, and can filter for businesses
with **no website at all** — which for a logo-and-branding offer is the single
best target there is. Sign-up gives $1 of credit with no deposit, and $1 buys
roughly 2,600 businesses at $0.372 per 1,000. There is also a free sandbox
(`DATAFORSEO_SANDBOX=1`) that returns dummy data in the same shape, for testing
the pipeline without spending.

### Setting DataForSEO up on your machine

1. Register at https://app.dataforseo.com/register — no card, $1 credit.
2. Open https://app.dataforseo.com/api-access and copy the **API password**.
   It is auto-generated and shown on that page. It is **not** your account
   password; using the account password is the usual mistake.
3. Put both in `.env` in your Sellbird folder:

```bash
DATAFORSEO_LOGIN=your-account-email
DATAFORSEO_PASSWORD=the-api-password-from-that-page
```

4. Check it is picked up. It should read `(ready)`, not `(needs setup)`:

```bash
sellbird discover --providers
```

5. Try it free first. The sandbox returns the same response shape with dummy
   data and is never charged — add `DATAFORSEO_SANDBOX=1` to `.env`, run
   discovery, confirm the pipeline works end to end, then remove that line.

6. See the projected spend before anything is called:

```bash
sellbird discover --provider dataforseo_listings --estimate
```

7. Then run it, capped:

```bash
sellbird discover --provider dataforseo_listings --max-spend 1.00
```

`--max-spend 1.00` keeps it inside the free signup credit. $1 buys roughly
2,600 businesses. Note DataForSEO needs a $50 minimum deposit to go past the
signup credit, so treat the first $1 as your test of whether the data is worth
it.

**The single best query for your offer.** DataForSEO can filter for businesses
with **no website at all**. A salon in Karachi with a Google listing, real
reviews and no website is the strongest possible prospect for a free logo and
a landing page. Ask for that filter before anything broader.

## Accounts to open

| For | Service | Free tier | Required? |
|---|---|---|---|
| Verifying addresses | [Reoon](https://www.reoon.com/email-verifier/) | 600/month | **Yes.** Without it every address is a "guess" and Sellbird never sends |
| Catch-all domains | [ZeroBounce](https://www.zerobounce.net) | 100/month | Recommended |
| Email patterns | [Hunter.io](https://hunter.io) | 25 searches/month | Recommended |
| Finding businesses | OpenStreetMap | unlimited | Free default. Thin coverage in Pakistan — expect to need the next row |
| Finding businesses properly | [DataForSEO](https://app.dataforseo.com/register) | $1 credit | Recommended. $0.372 per 1,000 businesses, and it can filter for businesses with no website at all |
| Search signals | [Serper.dev](https://serper.dev) | 2,500 queries | Optional |

Start with Reoon alone. Add DataForSEO when OpenStreetMap runs thin, which it
will for Karachi and Lahore.

## If you'd rather I set it up on your machine directly

Turn on Remote Control in the Claude desktop app (Settings → Claude Code →
Remote Control), share the folder you want Sellbird in, and tell me. I can then
install, configure and start it there, including the Gmail sign-in and the first
discovery run.
