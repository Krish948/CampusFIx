# CampusFix
Production-oriented **pilot candidate**, not a security-certified production deployment. React/TypeScript, Vite, Tailwind, shadcn-style Radix button, Supabase/PostgreSQL, Recharts, QRCode, optional Gemini/Resend. No real payments are collected. All application metrics are queried from authorized database records. The public site works without database configuration; authenticated operations require a real Supabase project.

## Start locally (Windows PowerShell or Linux)
1. Install Node.js 22+ and npm. Extract this archive; open a terminal in the campusfix folder.
2. Run `npm ci`.
3. Copy `.env.example` to `.env.local`: PowerShell `Copy-Item .env.example .env.local`; Linux `cp .env.example .env.local`.
4. Create a **new** Supabase project, copy the project URL and public anon key into VITE_SUPABASE_URL and VITE_SUPABASE_ANON_KEY. Never put the service-role key or Gemini/Resend secrets in VITE_ variables.
5. Apply migrations **in order** using Supabase CLI: `npx supabase login`, `npx supabase link --project-ref YOUR_REF`, `npx supabase db push`. The migration expects Supabase auth/storage/realtime schemas, not an arbitrary PostgreSQL instance. Review in a staging project before production.
6. In Supabase Auth settings enable email confirmation and configure Site URL and redirect URLs for localhost and your deployment. Set appropriate SMTP, password and session settings. The URLs include query strings for invitation/QR/recovery flow; test these with your actual site configuration.
7. Run `npm run dev`; open the localhost URL. Register an email account, verify the email, then create an institution. The default campus/building/ground floor/common area and categories are records created by the onboarding transaction; they are not analytics or fictitious user activity.
8. Create rooms and assets in the institution admin dashboard. Create invitations and share their one-time links privately. The recipient must sign in using the verified matching email. Set departments for workers/coordinators. Submit and resolve a real complaint using separate accounts.
9. `npm run build` compiles production output into dist. `npm run preview` serves it.

## Platform admin
Only a trusted operator may provision a platform admin through the Supabase SQL editor after that user's verified account exists:
```sql
insert into public.platform_admins(user_id) values ('AUTH_USER_UUID');
```
No frontend role can grant platform-admin privileges. The platform user can see aggregate platform counts, institution metadata and public inquiries, not tenant ticket details through ordinary RLS. The operator can suspend institutions or grant a pilot plan manually; this does not constitute a payment.

## Functions and worker
Deploy `npx supabase functions deploy classify` and `npx supabase functions deploy worker`. Configure server secrets via Supabase dashboard or CLI:
- GEMINI_API_KEY and GEMINI_MODEL (optional; default gemini-2.5-flash; verify model access)
- RESEND_API_KEY and EMAIL_FROM (verified sender)
- WORKER_SECRET (long cryptographically random secret)
- Supabase URL, anon key and service role are injected by Supabase runtime.
The classifier authenticates, checks tenant membership, enforces quota, validates category/priority JSON and provides a rules fallback when credentials/quota are absent. Avoid including PII in report text. It is a suggestion, not emergency triage.
Worker is POST only and authenticates the x-worker-secret header. Schedule it from Supabase Cron/pg_net or an external scheduler every 5–15 minutes, storing the secret in Vault/server secret manager; never bake it into SQL migration or browser bundle. Worker escalates overdue tickets, generates due preventive tickets, and sends eligible notifications using Resend with an idempotency key. Verify delivery/cron logs, email preference behavior, failure retry and timeout settings in staging. There is no actual cron configured by this ZIP. Email delivery is at-least-once within provider idempotency retention; monitor failures.

## Plans and payments
Pilot = 50 tickets/month, Starter = 500 and 200 AI requests/month, Professional = 5,000 and 1,000 AI requests/month (explicit fair-use pilot caps). Backend serializes monthly counters. Basic assignment is available on Pilot to support the essential repair workflow. Paid collection is deliberately disabled. Schema includes provider payment references and plan history. Before enabling Razorpay: create orders only on server, use INR paise, verify HMAC against raw webhook body with merchant webhook secret, store unique event/payment IDs, reconcile captured payments, authorize plan changes and handle refunds/cancellations. No webhook endpoint is exposed in this version, no fake successful payments.

## Demo
Use a dedicated disposable Supabase project with the migrations already applied. Run:
`CONFIRM_DISPOSABLE_DEMO=YES SUPABASE_URL=... SUPABASE_ANON_KEY=... SUPABASE_SERVICE_ROLE_KEY=... npm run seed:demo`
(use environment variables in PowerShell instead of inline shell assignments). Random temporary credentials are generated locally; never commit them. The fictional institution is explicitly marked DEMO, with role accounts, location, asset, and real sample ticket events. The script refuses to run without the explicit disposable-demo acknowledgement. It has not been run against live credentials in this delivery.

## Verification
`npm test`: Vitest unit and PGlite PostgreSQL integration tests. PGlite uses controlled auth/storage stand-ins and executes the real migrations (pgcrypto extension declaration omitted in local test because gen_random_uuid is built-in). It validates core DB logic, RLS, invitation email matching, workflow authorization, quota, notification events, QR access and cross-tenant references. It is not a substitute for Supabase Auth/Storage integration testing.
`npm run build`: TypeScript + Vite production build.
`npx playwright install chromium` then `npm run test:e2e`: public-site and responsive route smoke tests. If using installed Chromium, set CHROMIUM_PATH to its executable. Requires a build without configured credentials for the explicit unavailable-auth test.

## Deployment (Vercel)
Import the folder/repository as Vite; build npm run build, output dist. Add two public VITE_ environment variables in Vercel. Deploy Supabase migrations/functions separately. Configure Auth redirects to Vercel URL. Use HTTPS. Add actual domain to sitemap.xml and submit it only after public domain is chosen. Hash-based public navigation currently limits SEO crawlability; migrate to path routing before marketing launch. Dashboard UI adds noindex and robots.txt disallows app/auth paths; authentication/RLS, not robots, is the security boundary.
PWA includes manifest and icon. Offline caching of private tickets is intentionally disabled to protect tenant data; install behavior depends on browser. No service worker/offline draft storage included.

## Coverage and outstanding acceptance items
- Implemented: public marketing and database-backed inquiry submission; verified account registration/login/reset interface, membership onboarding/invites, tenant RLS, role-specific navigation and authorized queries; ticket creation, assignment, transitions, history, comments, photo storage and signed URLs, feedback, follow of already-authorized matching tickets; location/asset CRUD creation/search/list export, QR generation/deactivation, elapsed-hour SLA policies, worker escalation, event notifications, dashboard status/priority/trend/average/SLA metrics, plan quota and pilot plan changes, optional Gemini classification, worker Resend integration, professional schedule generation, platform aggregates and audit entries.
- Limited / missing: no dedicated full staff or coordinator KPI dashboards beyond scoped metrics/tickets; no department-level workload chart, satisfaction chart, building/category distribution, configurable date/category/location filters for all reports, or aggregate CSV. Asset/location list capped at 100 and management currently focused on creation rather than full update/delete/pagination. No full hierarchy display by room, custom branding editor or institution working-hours editor. QR asset and room supported; no dedicated building/floor QR types or PDF exporter. No advanced semantic duplicate scoring: exact active location/category plus text search restricted to already-authorized tickets. Staff recommendation RPC sorts by workload, not integrated into UI or skill/location scoring. No emergency response. No acceptance/reassignment request workflow, structured materials entries, or status-specific evidence enforcement. No AI administrative reporting; classification only. No pre-deadline scheduled reminders, business-hour SLA calculation, or configurable retention deletion. No platform announcements, granular support access, institution subscription audit viewer, full enterprise settings or commercial payment webhooks. Public inquiry rate limit is per email and needs infrastructure/IP bot mitigation before exposure. Privacy/terms are drafts requiring review. Email invites are shareable links, not automatic invitations through Resend.
- Security gates before production: test live auth/session/invitation/recovery and cross-tenant storage; run adversarial API/RLS tests in a real staging project, review grants, database migrations and SECURITY DEFINERs, verify cron/edge function secrets, rate-limit public endpoints, review data protection and retention, inspect uploaded MIME by file signature/scan, set production backup/restore and incident response, implement operational audit coverage and independent security review. Test payment webhook verification before enabling billing. No claims of zero critical vulnerabilities or complete eight-phase acceptance.
- No live Supabase, Gemini, Resend, Razorpay, Vercel account or real merchant credentials were supplied; no live deployment, payment or verified AI/email delivery claimed.

## Structure
src/ React UI, data helpers, typed ticket model, reusable button, styles
supabase/migrations/ five versioned migrations, normalized schema, RLS and RPCs
supabase/functions/ classification and scheduled-worker Edge Functions
tests/ database and unit tests; e2e/ browser smoke tests
scripts/ dedicated project demo seeder

### Results of this delivery
12 Vitest tests and 2 public browser smoke tests passed locally. TypeScript/Vite build passed. See docs/TEST-RESULTS.md and public landing screenshots. Browser smoke tests do not establish the authenticated end-to-end acceptance criteria. The build in dist uses no Supabase environment configuration and is for public preview only.
