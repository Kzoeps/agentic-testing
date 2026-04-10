# Hypercerts Scaffold — Feature Inventory

> Discovered via playwright-cli exploration on 2026-04-09
> URL: https://hypercerts-scaffold.vercel.app/

---

## Auth

- [ ] Sign in via ATProto handle (e.g. `kzoeps.bsky.social`)
- [ ] Sign in via Email OTP (8-digit code, 10 min expiry)
- [ ] Create account (handle or email)
- [ ] "Choose my own handle" option on email sign-up
- [ ] OAuth authorize screen showing exact ATProto scopes
- [ ] Profile menu — shows handle, links to Profile, Log out
- [ ] Session is fully server-side (no localStorage/sessionStorage/cookies on client)
- [ ] DPoP-bound access tokens (EC P-256)

---

## Hypercerts List (`/hypercerts`)

- [ ] Grid of **the logged-in user's hypercerts only** — not a global feed
- [ ] Each card shows: thumbnail image, name, description, date
- [ ] Clicking a card navigates to detail view
- [ ] Empty state UI when user has no certs — ⚠️ not yet verified (requires fresh account)

---

## Hypercert Detail (`/hypercerts/[at-uri]`)

- [ ] Hero banner image
- [ ] Title and description
- [ ] Created date and Work Period metadata
- [ ] AT URI displayed and linked to `pdsls.dev` for raw record inspection
- [ ] Edit button — navigates to `/hypercerts/[at-uri]/edit`
- [ ] Delete button — triggers confirmation modal: "Delete hypercert?" with cert name, "This action cannot be undone.", Cancel + Delete buttons
- [ ] Contributors section — shows count, lists contributor DIDs resolved to Bluesky profiles
- [ ] Measurements section — lists measurements or empty state
- [ ] Evidence section — lists evidence/attachments or empty state
- [ ] Evaluations section — lists evaluations or empty state
- [ ] Add Contributor / Add Measurement / Add Evidence / Add Evaluation action links
- [ ] Backlinks resolved via `constellation.microcosm.blue` (measurements, attachments, evaluations)
- [ ] Contributor profiles resolved via `public.api.bsky.app`

---

## Create Hypercert (`/hypercerts/create`) — 5-step wizard

### Step 1: Details
- [ ] Autofill Demo button (pre-fills with sample data)
- [ ] Hypercert Name (required, max 256 chars — `maxLength` enforced at input level, silently truncates, counter shows `N / 256 characters`)
- [ ] Short Description (required, max 300 chars — same pattern)
- [ ] Rights — Name, Identifier, Description (all required)
- [ ] Background image upload (PNG/JPG/WebP, max 5MB)
- [ ] Work Scope tags (add/remove multiple)
- [ ] Work Timeframe — From and To date pickers
- [ ] Contributors (optional)
- [ ] Submitting with empty required fields triggers browser-native validation tooltip: "Please fill out this field."
- [ ] "Next" button stays disabled until all required fields + From date are filled
- [ ] Saving step 1 creates the `org.hypercerts.claim.activity` record and chains to step 2 (does not persist across page refresh — each step creates its own ATProto record)

### Step 2: Evidence
- [ ] Attach link or file backing up the claim
- [ ] Chained from step 1 — navigates automatically after save
- [ ] Can be skipped

### Step 3: Location
- [ ] Add geographic location data
- [ ] Can be skipped

### Step 4: Measurement
- [ ] Add metric/value/unit
- [ ] Can be skipped

### Step 5: Evaluation
- [ ] Add evaluation summary
- [ ] Can be skipped

> Each step that is saved creates its own ATProto record linked to the cert. Steps chain automatically via Save & Next. Skipping a step leaves that record type absent on the cert.

---

## Edit Hypercert (`/hypercerts/[at-uri]/edit`)

- [ ] Edit name
- [ ] Edit description
- [ ] Edit work timeframe (from/to)
- [ ] Replace background image

---

## Add Contribution (`/hypercerts/[at-uri]/add/contribution`)

- [ ] Role / Title (required, max 100 chars)
- [ ] Description (optional, max 1000 chars)
- [ ] Work timeframe (started / finished)
- [ ] Skip or Save & Next
- [ ] Autofill Demo button
- [ ] Chains to next add step on Save & Next
- [ ] Each save creates a new `org.hypercerts.claim.contribution` record

---

## Add Measurement (`/hypercerts/[at-uri]/add/measurement`)

- [ ] Each save creates a new `org.hypercerts.context.measurement` record

- [ ] Metric, Value, Unit (required)
- [ ] Add Dates (optional)
- [ ] Add Methodology (optional)
- [ ] Add Evidence (optional)
- [ ] Add Locations (optional)
- [ ] Add Comment (optional)
- [ ] Skip or Save & Next
- [ ] Autofill Demo button

---

## Add Evaluation (`/hypercerts/[at-uri]/add/evaluation`)

- [ ] Each save creates a new `org.hypercerts.context.evaluation` record

- [ ] Summary (required, max 1000 chars)
- [ ] Add Score (optional)
- [ ] Add Content (optional)
- [ ] Add Measurements (optional)
- [ ] Add Location (optional)
- [ ] Skip or Save & Next
- [ ] Autofill Demo button

---

## Add Evidence (`/hypercerts/[at-uri]/add/evidence`)

- [ ] Each save creates a new `org.hypercerts.context.attachment` record

- [ ] Title (required, max 256 chars)
- [ ] Short Description (required, max 300 chars)
- [ ] Detailed Description (optional, max 30,000 chars)
- [ ] Attachment type — Link or File
- [ ] Link URL input
- [ ] Location — Reference existing (AT-URI) or Create New
- [ ] Skip or Save & Next
- [ ] Autofill Demo button

---

## Profile (`/profile`)

- [ ] Upload avatar image
- [ ] Upload banner image
- [ ] Display name
- [ ] Pronouns (max 20 chars)
- [ ] Bio
- [ ] Website
- [ ] Save Profile
- [ ] Change password link

---

## ATProto Lexicons Used

| Collection | Purpose |
|---|---|
| `org.hypercerts.claim.activity` | Core hypercert record |
| `org.hypercerts.claim.rights` | Rights info |
| `org.hypercerts.claim.contribution` | Contribution records |
| `org.hypercerts.claim.contributorInformation` | Contributor identity + weight |
| `org.hypercerts.workscope.tag` | Work scope tags |
| `org.hypercerts.context.measurement` | Measurements |
| `org.hypercerts.context.evaluation` | Evaluations |
| `org.hypercerts.context.attachment` | Evidence/attachments |
| `org.hypercerts.collection` | Collections |
| `org.hypercerts.funding.receipt` | Funding receipts |
| `app.certified.location` | Location data |
| `app.certified.actor.profile` | App profile |
| `app.bsky.actor.profile` | Bluesky profile sync |

---

## External Services

| Service | Purpose |
|---|---|
| `auth.certified.one` | OAuth + OTP auth server |
| `constellation.microcosm.blue` | Backlinks API — resolves related records |
| `public.api.bsky.app` | Resolves contributor DIDs to Bluesky profiles |
| `pdsls.dev` | Raw ATProto record inspector (linked in UI) |
| `hyperboards.org/default.webp` | Default cert background image |
