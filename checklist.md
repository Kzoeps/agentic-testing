# Hypercerts Scaffold E2E Checklist
> Target: https://hypercerts-scaffold.vercel.app

---

## OTP Helper

- Test email: `bumicerts-e2e-test@sharebot.net`
- mail.tm password: `bumicerts-test-2026`
- Get token: `POST https://api.mail.tm/token` with `{"address": "...", "password": "..."}`
- Get OTP: `GET https://api.mail.tm/messages` with `Authorization: Bearer <token>` — find message with "Hypercerts Scaffold" in subject, code is in `intro` field
- Load saved session: `playwright-cli state-load /Users/karma/hyperscaffold-monitor/auth-session.json`

---

## 1. Auth — Sign In Page (Unauthenticated)

Navigate to `https://hypercerts-scaffold.vercel.app/` without a session.

- [ ] Page title is "Hypercerts Scaffold"
- [ ] "Sign In" heading is visible
- [ ] "Choose how to continue" subtitle is visible
- [ ] "Handle" and "Email" tab options are present
- [ ] Handle tab is active by default with ATProto handle input
- [ ] Email tab switches to email input with placeholder `you@example.com`
- [ ] "Create Account" button is present in nav
- [ ] "Sign In" button is present in nav

---

## 2. Auth — Email OTP Flow

- [ ] Entering email and clicking "Continue" redirects to `auth.certified.one/oauth/authorize`
- [ ] OAuth page title is "Sign in to Hypercerts Scaffold"
- [ ] "We sent an 8-digit code to bu***@sharebot.net" confirmation shown
- [ ] 8-digit OTP input field present with placeholder `00000000`
- [ ] "Resend code" button present
- [ ] "Use different email" button present
- [ ] Entering correct OTP and clicking "Verify" proceeds to OAuth authorize screen
- [ ] Authorize screen shows "Hypercerts Scaffold wants to access your account"
- [ ] Requested permissions listed: Read and write posts, Access your profile, Manage your follows
- [ ] Clicking "Approve" redirects back to `hypercerts-scaffold.vercel.app`
- [ ] After sign-in: nav shows user avatar/initials ("BU"), no "Sign In" button
- [ ] After sign-in: "Hypercerts" and "Create" links visible in nav

---

## 3. Homepage (Authenticated)

- [ ] Hero heading: "Create Impact Claims That Matter"
- [ ] Subtext: "Build verifiable hypercerts on AT Protocol..."
- [ ] "Create Hypercert" CTA button present
- [ ] "View My Hypercerts" button present
- [ ] "Why Hypercerts?" section present with 3 items: Decentralized Identity, Rich Metadata, Production Ready
- [ ] Session info section shows signed-in DID and handle
- [ ] CTA at bottom: "Ready to create your first hypercert?"

---

## 4. Hypercerts List (`/hypercerts`)

- [ ] Page title contains "Hypercerts"
- [ ] Shows **only the logged-in user's** hypercerts — not a global feed
- [ ] Cards show: thumbnail image, name, description, date
- [ ] Clicking a card navigates to `/hypercerts/[at-uri]`

---

## 5. Hypercert Detail (`/hypercerts/[at-uri]`)

- [ ] Hero banner image displayed
- [ ] Cert title shown as `h1`
- [ ] Description shown below title
- [ ] "Created" date shown
- [ ] "Work Period" shown (may be "—" if not set)
- [ ] AT URI displayed and linked to `pdsls.dev`
- [ ] "Edit" button present
- [ ] "Delete" button present
- [ ] Contributors section present with count
- [ ] Measurements section present (or "No measurements found")
- [ ] Evidence section present (or "No evidence found")
- [ ] Evaluations section present (or "No evaluations found")
- [ ] "Add Contributor", "Add Measurement", "Add Evidence", "Add Evaluation" links present
- [ ] "Back to Hypercerts" link present

---

## 6. Delete Hypercert

- [ ] Clicking "Delete" opens confirmation modal
- [ ] Modal heading: "Delete hypercert?"
- [ ] Modal body includes cert name and "This action cannot be undone."
- [ ] "Cancel" button closes modal without deleting
- [ ] "Delete" button deletes and redirects to `/hypercerts`

---

## 7. Create Hypercert — Step 1: Details (`/hypercerts/create`)

- [ ] Page title: "Create Hypercert"
- [ ] Sidebar shows 5 steps: Details, Evidence, Location, Measurement, Evaluation
- [ ] "Step 1 of 5" shown
- [ ] "Autofill Demo" button fills all fields with sample data
- [ ] Hypercert Name field present (required, max 256 chars — `maxLength` enforced, silently truncates)
- [ ] Char counter shows `N / 256 characters`
- [ ] Short Description field present (required, max 300 chars)
- [ ] Rights section: Name, Identifier, Description fields (all required)
- [ ] Background image upload present (PNG/JPG/WebP, max 5MB)
- [ ] Work Scope tag input — can add and remove multiple tags
- [ ] Work Timeframe — From and To date pickers
- [ ] Contributors section (optional, collapsible)
- [ ] Submitting empty form shows browser-native "Please fill out this field." tooltip
- [ ] "Next" button disabled until all required fields + From date filled
- [ ] Saving creates `org.hypercerts.claim.activity` record and chains to step 2

---

## 8. Create Hypercert — Steps 2–5

- [ ] Step 2 (Evidence): reachable after step 1, can be skipped
- [ ] Step 3 (Location): reachable after step 2, can be skipped
- [ ] Step 4 (Measurement): reachable after step 3, can be skipped
- [ ] Step 5 (Evaluation): reachable after step 4, can be skipped
- [ ] Each saved step creates its own linked ATProto record
- [ ] Completing or skipping all steps lands back on the cert detail page

---

## 9. Edit Hypercert (`/hypercerts/[at-uri]/edit`)

- [ ] Page heading: "Edit Hypercert"
- [ ] Name field pre-filled with current value
- [ ] Description field pre-filled
- [ ] Work Timeframe fields present
- [ ] Background image upload present
- [ ] "Save Changes" button (disabled until a field is changed)

---

## 10. Add Contribution (`/hypercerts/[at-uri]/add/contribution`)

- [ ] Page heading: "Add Contribution to Hypercert"
- [ ] "Autofill Demo" button present
- [ ] Role / Title field (required, max 100 chars)
- [ ] Description field (optional, max 1000 chars)
- [ ] Work timeframe (started / finished) date pickers
- [ ] "Back", "Skip", "Save & Next" buttons present
- [ ] "Save & Next" disabled until required fields filled
- [ ] Saving creates `org.hypercerts.claim.contribution` record

---

## 11. Add Measurement (`/hypercerts/[at-uri]/add/measurement`)

- [ ] Page heading: "Add Measurement to Hypercert"
- [ ] "Autofill Demo" button present
- [ ] Metric, Value, Unit fields (required)
- [ ] "Add Dates", "Add Methodology", "Add Evidence", "Add Locations", "Add Comment" optional expandable sections
- [ ] "Back", "Skip", "Save & Next" buttons present
- [ ] Saving creates `org.hypercerts.context.measurement` record

---

## 12. Add Evidence (`/hypercerts/[at-uri]/add/evidence`)

- [ ] Page heading: "Add Evidence to Hypercert"
- [ ] "Autofill Demo" button present
- [ ] Title (required, max 256 chars)
- [ ] Short Description (required, max 300 chars)
- [ ] Detailed Description (optional, max 30,000 chars)
- [ ] Attachment type toggle: "Link" or "File"
- [ ] Link URL input with placeholder `https://example.com/location.json`
- [ ] Location section: "Reference (AT-URI)" or "Create New Location" options
- [ ] "Back", "Skip", "Save & Next" buttons present
- [ ] Saving creates `org.hypercerts.context.attachment` record

---

## 13. Add Evaluation (`/hypercerts/[at-uri]/add/evaluation`)

- [ ] Page heading: "Add Evaluation to Hypercert"
- [ ] "Autofill Demo" button present
- [ ] Summary field (required, max 1000 chars)
- [ ] "Add Score", "Add Content", "Add Measurements", "Add Location" optional expandable sections
- [ ] "Back", "Skip", "Save & Next" buttons present
- [ ] Saving creates `org.hypercerts.context.evaluation` record

---

## 14. Profile (`/profile`)

- [ ] Page heading: "Profile"
- [ ] Avatar upload present
- [ ] Banner image upload present
- [ ] Display Name field
- [ ] Pronouns field (max 20 chars)
- [ ] Bio field
- [ ] Website field
- [ ] "Save Profile" button
- [ ] "Change password" link present

---

## 15. Error States

- [ ] Empty required fields on create form → browser-native "Please fill out this field." tooltip on submit
- [ ] Char limits enforced silently via `maxLength` on input — no extra error message shown
- [ ] Server-side errors surface as toast notifications
