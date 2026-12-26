# CampusFix

<p align="center">
  <strong>A secure, multi-tenant campus maintenance and issue-management platform.</strong>
</p>

<p align="center">
  <a href="https://github.com/Krish948/CampusFIx"><img src="https://img.shields.io/badge/GitHub-CampusFIx-181717?logo=github" alt="GitHub repository"></a>
  <img src="https://img.shields.io/badge/React-19-087EA4?logo=react&logoColor=white" alt="React 19">
  <img src="https://img.shields.io/badge/TypeScript-5.7-3178C6?logo=typescript&logoColor=white" alt="TypeScript 5.7">
  <img src="https://img.shields.io/badge/Vite-6-646CFF?logo=vite&logoColor=white" alt="Vite 6">
  <img src="https://img.shields.io/badge/Supabase-PostgreSQL-3ECF8E?logo=supabase&logoColor=white" alt="Supabase PostgreSQL">
  <img src="https://img.shields.io/badge/Project-Private-red" alt="Private project">
</p>

> [!IMPORTANT]
> CampusFix is a **production-oriented pilot candidate**, not a security-certified production deployment. Review the [security gates](#-security-and-production-readiness) before exposing it to real users.

CampusFix gives educational institutions one workspace for reporting maintenance issues, assigning work, tracking repairs, managing assets and locations, analyzing service performance, and communicating with stakeholders.

The public marketing site works without a configured database. Authenticated institution workflows require a real Supabase project and the included migrations.

---

## 📚 Table of Contents

<details open>
<summary><strong>Expand / collapse the full navigation</strong></summary>

| Section | Description |
|---|---|
| [Overview](#-overview) | What CampusFix is and who it is for |
| [Interactive Feature Explorer](#-interactive-feature-explorer) | Expandable capability guide |
| [Product Screens](#-product-screens) | Public desktop and mobile previews |
| [Architecture](#-architecture) | Application and data flow |
| [Technology Stack](#-technology-stack) | Core tools and libraries |
| [Quick Start](#-quick-start) | Run the project locally |
| [Supabase Setup](#-supabase-setup) | Database, auth, storage, and functions |
| [Environment Variables](#-environment-variables) | Public and server-only configuration |
| [Core Workflows](#-core-workflows) | Ticket, QR, onboarding, and worker flows |
| [Roles and Permissions](#-roles-and-permissions) | Who can perform each action |
| [Plans and Billing](#-plans-and-billing) | Pilot limits and payment status |
| [Testing and Verification](#-testing-and-verification) | Build, unit, integration, and browser checks |
| [Deployment](#-deployment) | Vercel and Supabase deployment |
| [Project Structure](#-project-structure) | Repository map |
| [Security and Production Readiness](#-security-and-production-readiness) | Required checks before launch |
| [Known Limitations](#-known-limitations) | Current scope and missing acceptance items |
| [Troubleshooting](#-troubleshooting) | Common setup issues |
| [Contributing](#-contributing) | How to make changes safely |

</details>

---

## 🌟 Overview

CampusFix connects reporters, coordinators, administrators, and maintenance staff in a tenant-isolated environment.

| Audience | Primary goal | Main capabilities |
|---|---|---|
| Students and faculty | Report issues quickly | Submit tickets, select locations/assets, follow authorized tickets, provide feedback |
| Maintenance staff | Resolve assigned work | View assignments, update status, add comments, upload evidence |
| Coordinators | Route and monitor work | Review tickets, assign staff, escalate issues, inspect metrics |
| Institution admins | Operate the workspace | Manage members, departments, locations, assets, settings, plans, and invitations |
| Platform admins | Operate across institutions | View aggregate platform metrics and manage institution activation |

### At a glance

| Metric | Current project status |
|---:|---|
| Frontend | React 19 + TypeScript |
| Database | Supabase/PostgreSQL with RLS |
| Migrations | 5 versioned SQL migrations |
| Unit/integration tests | 12 passing |
| Browser smoke tests | 2 passing |
| Payment collection | Disabled |
| Live external integrations | Not verified in this repository |

---

## 🧭 Interactive Feature Explorer

Use the expandable sections below to explore the implemented capability areas.

<details>
<summary><strong>🎫 Ticket lifecycle and collaboration</strong></summary>

| Capability | Included | Notes |
|---|:---:|---|
| Ticket creation | ✅ | Title, description, category, room, optional asset, and priority |
| Workflow transitions | ✅ | Role-aware status transitions and ticket history |
| Assignment | ✅ | Admin/coordinator assignment to authorized staff |
| Comments | ✅ | Authorized ticket discussion |
| Followers | ✅ | Follow already-authorized matching tickets |
| Feedback | ✅ | Reporter rating and comments after resolution |
| Duplicate hints | ✅ | Exact location/category matching plus text search |
| Acceptance/reassignment requests | ❌ | Not implemented |

</details>

<details>
<summary><strong>📍 Locations, assets, and QR reporting</strong></summary>

| Capability | Included | Notes |
|---|:---:|---|
| Campus/building/floor/room hierarchy | ✅ | Database schema and institution setup |
| Asset management | ✅ | Create, list, search, and export within current limits |
| Room QR codes | ✅ | Generate and deactivate QR codes |
| Asset QR codes | ✅ | Resolve room and asset context |
| Building/floor QR codes | ❌ | Dedicated QR types are not implemented |
| Full update/delete/pagination | ❌ | Management is currently creation-focused |

</details>

<details>
<summary><strong>📊 Analytics and reporting</strong></summary>

| Capability | Included | Notes |
|---|:---:|---|
| Status and priority distributions | ✅ | Database-backed metrics |
| Category, department, building, and location charts | ✅ | Authorized workspace metrics |
| Trend chart | ✅ | Complaint activity over time |
| Resolution time and SLA compliance | ✅ | Calculated from ticket records |
| Date/category/department/location filters | ✅ | Detailed metrics supports these filters |
| CSV export | ✅ | Ticket-page and analytics export |
| Full staff/coordinator KPI dashboards | ❌ | Scoped metrics only |
| Aggregate CSV report | ❌ | Not implemented |

</details>

<details>
<summary><strong>🤖 AI, email, and scheduled operations</strong></summary>

| Capability | Included | Notes |
|---|:---:|---|
| Optional Gemini classification | ✅ | Rules fallback when credentials/quota are unavailable |
| Worker escalation | ✅ | Escalates overdue tickets |
| Preventive maintenance generation | ✅ | Creates due maintenance tickets |
| Resend email integration | ✅ | Eligible notifications with idempotency |
| Scheduled worker | ✅ | Deploy and schedule externally |
| Pre-deadline reminders | ❌ | Not implemented |
| Automatic email invitations | ❌ | Invitations are shareable links |

</details>

<details>
<summary><strong>🔐 Security and tenant isolation</strong></summary>

| Capability | Included | Notes |
|---|:---:|---|
| Institution-scoped database rows | ✅ | Tenant identifiers on core records |
| PostgreSQL RLS | ✅ | Authorized reads and writes |
| Role-aware RPCs | ✅ | Admin, coordinator, staff, faculty, and student workflows |
| Secure storage policies | ✅ | Ticket-file path and membership checks |
| Platform admin separation | ✅ | Provisioned only through trusted SQL |
| Production adversarial testing | ❌ | Required before launch |
| Independent security review | ❌ | Required before launch |

</details>

---

## 🖼️ Product Screens

| Desktop | Mobile |
|---|---|
| [![CampusFix desktop preview](docs/public-desktop.png)](docs/public-desktop.png) | [![CampusFix mobile preview](docs/public-mobile.png)](docs/public-mobile.png) |

> The screenshots represent the public application. Authenticated, tenant-specific screens require a configured Supabase project.

---

## 🏗️ Architecture

```mermaid
flowchart LR
    U[Browser / Mobile] --> V[Vite + React UI]
    V --> A[Supabase Auth]
    V --> DB[PostgreSQL + RLS]
    V --> ST[Ticket File Storage]
    V --> RPC[Security-definer RPCs]
    RPC --> DB
    DB --> W[Worker Edge Function]
    W --> AI[Gemini - optional]
    W --> MAIL[Resend - optional]
    W --> DB
```

### Runtime responsibilities

| Layer | Responsibility |
|---|---|
| React/TypeScript UI | Public pages, authenticated workspace, role-specific navigation, forms, tables, charts, and exports |
| Supabase Auth | Account registration, login, password recovery, session handling, and verified identities |
| PostgreSQL | Normalized tenant data, ticket history, subscriptions, usage counters, audit records, and schedules |
| Row Level Security | Restricts reads and writes to authorized users and institutions |
| RPC functions | Encapsulate workflow authorization and multi-table operations |
| Storage | Stores ticket images with scoped access policies |
| Edge Functions | Optional AI classification and scheduled maintenance/email work |

### Data flow

1. A user signs in through Supabase Auth.
2. The UI resolves the user's institution memberships and role.
3. Queries and RPC calls include the institution identifier.
4. PostgreSQL RLS and workflow functions validate tenant and role authorization.
5. The UI renders only authorized records.
6. Scheduled worker operations execute separately with a protected secret.

---

## 🧰 Technology Stack

| Category | Technology |
|---|---|
| UI | React 19, TypeScript 5.7 |
| Build | Vite 6 |
| Styling | Tailwind CSS, custom CSS, Radix Slot |
| Charts | Recharts |
| QR generation | `qrcode` |
| Backend | Supabase Auth, PostgreSQL, Storage, Edge Functions |
| Tests | Vitest, PGlite, Playwright |
| Deployment | Vercel for the frontend, Supabase for backend services |

---

## 🚀 Quick Start

### Requirements

| Tool | Recommended |
|---|---|
| Node.js | 22 or newer |
| npm | Included with Node.js |
| Supabase project | Required for authenticated workflows |
| Supabase CLI | Required for migrations/functions |
| Chromium | Required only for browser smoke tests |

### 1. Install dependencies

```powershell
npm ci
```

### 2. Configure the frontend

Create `.env.local` in the project root:

```env
VITE_SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co
VITE_SUPABASE_ANON_KEY=YOUR_SUPABASE_ANON_KEY
```

The public site can run without these values. Authenticated features will remain unavailable until valid public Supabase values are supplied.

### 3. Start the development server

```powershell
npm run dev
```

Open the localhost URL printed by Vite.

### 4. Build the application

```powershell
npm run build
```

The production bundle is written to `dist/`.

---

## 🗄️ Supabase Setup

> [!WARNING]
> The migrations expect Supabase Auth, Storage, and Realtime schemas. They are not intended for an arbitrary PostgreSQL instance.

### Apply migrations

```powershell
npx supabase login
npx supabase link --project-ref YOUR_PROJECT_REF
npx supabase db push
```

Apply in a staging project first. Review all migrations, grants, RLS policies, and `SECURITY DEFINER` functions before production use.

### Configure Auth

In Supabase Auth settings:

1. Enable email confirmation.
2. Set the Site URL to your local or deployed frontend.
3. Add localhost and production redirect URLs.
4. Configure SMTP, password policy, and session settings.
5. Test invitation, QR, recovery, and email-confirmation links.

### Create the storage bucket

The database migration expects a `ticket-files` bucket. Confirm its policies and file restrictions in a staging project before using uploads.

### Deploy Edge Functions

```powershell
npx supabase functions deploy classify
npx supabase functions deploy worker
```

The `classify` function uses JWT verification. The `worker` function uses a protected `x-worker-secret` header.

### Seed a disposable demo

Use only a dedicated, disposable Supabase project:

```powershell
$env:CONFIRM_DISPOSABLE_DEMO="YES"
$env:SUPABASE_URL="https://YOUR_PROJECT_REF.supabase.co"
$env:SUPABASE_ANON_KEY="YOUR_ANON_KEY"
$env:SUPABASE_SERVICE_ROLE_KEY="YOUR_SERVICE_ROLE_KEY"
npm run seed:demo
```

The seeder refuses to run without the explicit acknowledgement and creates fictional demo accounts, locations, assets, and ticket events. Never commit or reuse live credentials.

---

## 🔑 Environment Variables

### Frontend variables

| Variable | Required | Purpose |
|---|:---:|---|
| `VITE_SUPABASE_URL` | For authenticated features | Supabase project URL |
| `VITE_SUPABASE_ANON_KEY` | For authenticated features | Public anon key |

> [!CAUTION]
> Never place a Supabase service-role key, Gemini key, Resend key, or worker secret in a `VITE_` variable. `VITE_` values are included in browser bundles.

### Server-only secrets

| Secret | Required | Purpose |
|---|:---:|---|
| `GEMINI_API_KEY` | Optional | Gemini classification |
| `GEMINI_MODEL` | Optional | Model name; defaults to `gemini-2.5-flash` |
| `RESEND_API_KEY` | Optional | Email delivery |
| `EMAIL_FROM` | Optional | Verified sender address |
| `WORKER_SECRET` | Worker | Protects scheduled worker requests |

Supabase URL, anon key, and service-role values are injected by the Supabase runtime for deployed functions.

---

## 🔄 Core Workflows

### Ticket lifecycle

```mermaid
stateDiagram-v2
    [*] --> SUBMITTED
    SUBMITTED --> UNDER_REVIEW
    SUBMITTED --> REJECTED
    SUBMITTED --> DUPLICATE
    SUBMITTED --> CANCELLED
    UNDER_REVIEW --> ASSIGNED
    ASSIGNED --> IN_PROGRESS
    IN_PROGRESS --> RESOLVED
    IN_PROGRESS --> ON_HOLD
    RESOLVED --> VERIFIED
    RESOLVED --> REOPENED
    VERIFIED --> CLOSED
    ON_HOLD --> IN_PROGRESS
    REOPENED --> IN_PROGRESS
```

### Institution onboarding

1. Create and verify an email account.
2. Create an institution.
3. The onboarding transaction creates baseline campus/building/floor/category records.
4. Add departments, rooms, and assets.
5. Invite users with one-time links.
6. Verify the recipient's matching email and role.

### QR reporting

1. Create a room or asset QR code.
2. Share or print the QR target.
3. Open the link from a browser.
4. Resolve the room/asset context.
5. Sign in and submit an authorized ticket.

### Scheduled worker

1. Configure `WORKER_SECRET` in Supabase or your server secret manager.
2. Schedule the worker every 5–15 minutes through Supabase Cron, `pg_net`, or an external scheduler.
3. Send the secret using `x-worker-secret`.
4. Monitor execution, retries, timeouts, and email delivery.

---

## 👥 Roles and Permissions

| Role | Typical permissions |
|---|---|
| `admin` | Institution setup, membership, assignment, workflow transitions, plans, and settings |
| `coordinator` | Department-scoped review, assignment, escalation, and monitoring |
| `staff` | Work on assigned tickets and update progress/resolution |
| `faculty` | Submit reports and interact with authorized tickets |
| `student` | Submit reports and interact with authorized tickets |
| Platform admin | Aggregate platform metrics and institution activation only |

Authorization is enforced by PostgreSQL RLS and RPC functions. Frontend role checks improve usability but are not the security boundary.

---

## 💳 Plans and Billing

| Plan | Ticket limit | AI limit | Billing status |
|---|---:|---:|---|
| Free Pilot | 50/month | — | Available |
| Starter | 500/month | 200/month | Paid collection disabled |
| Professional | 5,000/month | 1,000/month | Paid collection disabled |

The database includes payment references and plan history, but no payment webhook endpoint or real payment collection is enabled in this version.

Before enabling Razorpay or another provider:

- Create orders only on a trusted server.
- Use INR paise.
- Verify HMAC against the raw webhook body.
- Store unique event/payment identifiers.
- Reconcile captured payments.
- Authorize plan changes.
- Implement refund/cancellation handling.

---

## ✅ Testing and Verification

| Command | Purpose |
|---|---|
| `npm test` | Run Vitest unit and PGlite PostgreSQL integration tests |
| `npm run build` | Type-check and create the Vite production bundle |
| `npm run test:e2e` | Run Playwright public-site smoke tests |
| `npm run preview` | Serve the built `dist/` bundle locally |

### Current local results

| Check | Result |
|---|---|
| Vitest | 12/12 passing |
| TypeScript/Vite build | Passing |
| Playwright smoke tests | 2/2 passing |
| Authenticated browser workflow | Not tested |
| Live Supabase integration | Not tested |
| Live Gemini/Resend delivery | Not tested |

For details, see [docs/TEST-RESULTS.md](docs/TEST-RESULTS.md).

### Browser test setup

```powershell
npx playwright install chromium
npm run test:e2e
```

If Chromium is installed elsewhere:

```powershell
$env:CHROMIUM_PATH="C:\path\to\chromium.exe"
npm run test:e2e
```

---

## 🌐 Deployment

### Frontend on Vercel

1. Import the repository as a Vite project.
2. Set build command to `npm run build`.
3. Set output directory to `dist`.
4. Add `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY`.
5. Configure Supabase Auth redirects to the deployed URL.
6. Use HTTPS and verify the production domain.

The included `vercel.json` rewrites non-file routes to `index.html`, adds security headers, and applies `noindex` to `/app` routes.

### Backend

Deploy migrations and Edge Functions separately to Supabase. Configure server-only secrets in the Supabase dashboard or secret manager.

### Deployment caveat

The application currently uses hash-based navigation. This is convenient for static hosting but limits SEO crawlability. Use path-based routing before a marketing launch.

---

## 📁 Project Structure

```text
campusfix/
├── docs/                    # Verification report and public screenshots
├── e2e/                     # Playwright browser smoke tests
├── public/                  # Icons and PWA manifest
├── scripts/                 # Disposable demo seeder
├── src/
│   ├── components/ui/       # Reusable UI components
│   ├── db.ts                # Supabase client and query helpers
│   ├── main.tsx             # Public and authenticated application UI
│   ├── model.ts             # Ticket types, workflow actions, CSV helpers
│   └── style.css            # Application styles
├── supabase/
│   ├── functions/
│   │   ├── classify/        # Optional AI classification
│   │   └── worker/          # Scheduled escalation and notifications
│   └── migrations/          # Versioned schema, RLS, and RPC migrations
├── tests/                   # Vitest unit and database tests
├── package.json             # Scripts and dependencies
└── vercel.json              # Vercel routing and security headers
```

---

## 🛡️ Security and Production Readiness

> [!CAUTION]
> Do not treat the local test suite as proof of production security.

Before a production launch:

- [ ] Test live Auth, sessions, invitations, recovery, and cross-tenant storage.
- [ ] Run adversarial API and RLS tests in a real staging project.
- [ ] Review grants, migrations, RLS policies, and all `SECURITY DEFINER` functions.
- [ ] Verify Edge Function and cron secrets.
- [ ] Add rate limiting to public endpoints and bot mitigation.
- [ ] Inspect uploaded file signatures and scan uploads.
- [ ] Review privacy, terms, retention, and data deletion policies.
- [ ] Configure backups, restore drills, incident response, and operational audit coverage.
- [ ] Test payment webhook verification before enabling billing.
- [ ] Complete an independent security review.

CampusFix is not an emergency-response service. Do not use it for emergency triage.

---

## ⚠️ Known Limitations

| Area | Current limitation |
|---|---|
| Dashboards | No dedicated full staff/coordinator KPI dashboard |
| Reports | No configurable aggregate CSV or full report filtering |
| Assets | List is capped; update/delete/pagination are incomplete |
| Hierarchy | No full hierarchy display or custom branding editor |
| QR | No dedicated building/floor QR types or PDF exporter |
| Duplicate detection | Exact location/category plus text search, not semantic scoring |
| Staff recommendation | Database RPC exists; UI and skill/location scoring are incomplete |
| Workflow | No acceptance/reassignment request workflow |
| Evidence | No status-specific evidence enforcement |
| SLA | No business-hour calculation or pre-deadline reminders |
| Retention | No configurable deletion workflow |
| Billing | No payment webhooks or live merchant integration |
| Public inquiry | Per-email rate limiting needs infrastructure/IP mitigation |

---

## 🧯 Troubleshooting

<details>
<summary><strong>Authenticated features say Supabase is not configured</strong></summary>

Confirm `.env.local` exists and contains:

```env
VITE_SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co
VITE_SUPABASE_ANON_KEY=YOUR_ANON_KEY
```

Restart the Vite development server after changing environment variables.

</details>

<details>
<summary><strong>Login succeeds but the workspace is empty</strong></summary>

Confirm that:

- The account is verified.
- The account has an institution membership.
- The membership is active.
- The correct Supabase project is configured.
- Migrations were applied to that project.

</details>

<details>
<summary><strong>Migration or RPC errors appear</strong></summary>

Apply migrations in order and verify that Supabase Auth, Storage, and Realtime schemas exist. Review the migration error before retrying; do not manually edit a live database without a backup.

</details>

<details>
<summary><strong>Browser tests cannot find Chromium</strong></summary>

Run:

```powershell
npx playwright install chromium
```

Or set `CHROMIUM_PATH` to a valid Chromium executable.

</details>

<details>
<summary><strong>Push or authentication fails on GitHub</strong></summary>

Use GitHub's credential manager or a personal access token with repository access:

```powershell
git credential-manager github login --browser
git push -u origin main
```

</details>

---

## 🤝 Contributing

1. Create a focused feature branch.
2. Keep changes scoped to one behavior or workflow.
3. Reuse existing helpers and patterns.
4. Add or update focused tests for introduced behavior.
5. Run `npm test` and `npm run build`.
6. Review the staged diff for secrets or generated files.
7. Open a pull request with test evidence and migration impact.

Never commit `.env`, `.env.local`, service-role keys, API keys, or credentials.

---

## 📖 Additional Resources

| Resource | Purpose |
|---|---|
| [Verification report](docs/TEST-RESULTS.md) | Latest local test/build evidence |
| [Desktop preview](docs/public-desktop.png) | Public landing-page screenshot |
| [Mobile preview](docs/public-mobile.png) | Mobile public-page screenshot |
| [GitHub repository](https://github.com/Krish948/CampusFIx) | Source repository |

---

<p align="center">
  <strong>CampusFix — report it, route it, resolve it.</strong>
</p>


## Sign-in portals and joining an existing institution

The public Log in page offers six portals: Student, Faculty, Maintenance Staff, Department Coordinator, Institution Admin and Platform Super Admin. The choice is a navigation preference only; the server-authorized membership determines access. New institution registration is separate from existing institution access and is available from the Institution Admin portal in the UI. The registration RPC creates a new isolated tenant, not admin access to an existing one.

Existing students, faculty, staff and coordinators must be invited by an admin from People → Invite member. Copy the generated link, open it in a separate browser session, and register or sign in with the invited email. Confirm the email if required, then accept the invitation. A signed-in user without membership can also paste an invitation link or token. Use distinct accounts to test roles; never manually change a user’s role from the client. A platform admin is provisioned only by a trusted database operator.
