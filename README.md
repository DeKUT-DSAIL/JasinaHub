# JasinaHub

> A speech and text data collection platform for low-resource African languages. Built with a focus on user experience, accessibility, and robust user and data management. The platform enables community-driven data collection by providing an accessible web interface where volunteers can record naturally elicited responses or read-speech responses to supplied prompts in their native languages. The transcription workflow allows for the transcription of validated recordings, producing paired audio–transcription datasets suitable for downstream machine learning tasks.

[![TypeScript](https://img.shields.io/badge/TypeScript-007ACC?style=flat&logo=typescript&logoColor=white)](https://www.typescriptlang.org/)
[![React](https://img.shields.io/badge/React-20232A?style=flat&logo=react&logoColor=61DAFB)](https://react.dev/)
[![Vite](https://img.shields.io/badge/Vite-646CFF?style=flat&logo=vite&logoColor=white)](https://vitejs.dev/)
[![Tailwind CSS](https://img.shields.io/badge/Tailwind_CSS-38B2AC?style=flat&logo=tailwind-css&logoColor=white)](https://tailwindcss.com/)
[![Supabase](https://img.shields.io/badge/Supabase-3ECF8E?style=flat&logo=supabase&logoColor=white)](https://supabase.com/)
[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25526614.svg)](https://doi.org/10.5281/zenodo.25526614)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

[**Live Demo**](https://jasinahub.vercel.app) • [**Quick Start**](#quick-start) • [**Deployment**](#deployment) • [**Database Setup**](#3-set-up-database-supabase-cloud--no-docker) • [**Architecture**](docs/ARCHITECTURE.md) • [**Documentation**](#documentation-index)

---

## How It Works

The platform operates across three integrated user roles:

```
  ┌────────────────────────┐      ┌────────────────────────┐      ┌────────────────────────┐
  │  1. Record             │      │  2. Transcribe         │      │  3. Curate & Export    │
  │  (Volunteers)          │ ───► │  (Transcribers)        │ ───► │  (Administrators)      │
  │  Answer prompts        │      │  Listen to audio and   │      │  Review quality,       │
  │  in local languages    │      │  provide verbatim      │      │  accept/reject records,│
  │  via mobile or PWA.    │      │  transcriptions.       │      │  and export ZIPs.      │
  └────────────────────────┘      └────────────────────────┘      └────────────────────────┘
```

<p align="center">
  <img src="public/docs/data-collection-platform-flowchart.png" alt="JasinaHub end-to-end flowchart: signup, consent, recording, validation, transcription, and ASR export" width="700" />
</p>

---

## Tech Stack

| Layer                  | Technologies                                                                                   |
| ---------------------- | ---------------------------------------------------------------------------------------------- |
| **Frontend**           | React 18, TypeScript, Vite, Tailwind CSS, shadcn/ui, React Router v6, TanStack Query, Recharts |
| **Backend & Database** | PostgreSQL, Supabase Auth, Row-Level Security (RLS), Supabase Storage, Deno Edge Functions     |
| **Mobile & Offline**   | Progressive Web App (PWA), Service Workers, IndexedDB local fallback queue                     |

---

## Quick Start

### 1. Prerequisites (Install Node.js)

JasinaHub requires **Node.js 18+** (or Bun 1.x) and **npm**. Follow the installation instructions for your operating system:

#### Windows

- **Installer (Recommended):** Download and run the Windows Installer (.msi) from [nodejs.org](https://nodejs.org/).
- **Winget:** Run the following command in PowerShell:
  ```powershell
  winget install OpenJS.NodeJS.LTS
  ```

#### macOS

- **Installer (Recommended):** Download and run the macOS Installer (.pkg) from [nodejs.org](https://nodejs.org/).
- **Homebrew:**
  ```bash
  brew install node
  ```

#### Linux

- **Ubuntu / Debian:**
  ```bash
  curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
  sudo apt-get install -y nodejs
  ```
- **Fedora / RHEL:**
  ```bash
  sudo dnf install -y nodejs npm
  ```
- **Arch Linux:**
  ```bash
  sudo pacman -S nodejs npm
  ```

#### Verify Installation

Confirm that Node.js and npm are installed:

```bash
node -v   # Expected: v18.0.0 or higher
npm -v    # Expected: v9.0.0 or higher
```

### 2. Fork & Clone Your Repository

To use, customize, or deploy JasinaHub, work from your own GitHub fork:

1. Navigate to [github.com/DeKUT-DSAIL/JasinaHub](https://github.com/DeKUT-DSAIL/JasinaHub).
2. Click the **Fork** button (top-right) to create an independent copy under your personal GitHub account or organization.
3. Clone your forked repository to your local machine:

```bash
# Replace <your-username> with your GitHub username
git clone https://github.com/<your-username>/JasinaHub.git
cd JasinaHub

# Install dependencies
npm install
```

4. (Recommended) Configure the original parent repository as an `upstream` remote so you can sync future updates:

```bash
git remote add upstream https://github.com/DeKUT-DSAIL/JasinaHub.git
```

All your local commits and pushes (`git push origin main`) will publish directly to your personal fork without affecting the parent repository.

### 3. Set Up Database (Supabase Cloud — No Docker)

1. Create a free project at [supabase.com/dashboard](https://supabase.com/dashboard).
2. Open the **SQL Editor** (`>_`) in your Supabase dashboard and click **New query**.
3. Open [`supabase/setup_complete.sql`](supabase/setup_complete.sql) from this repository, copy its contents, paste into the SQL Editor, and click **Run**.
4. In **Authentication → Providers → Email**, toggle OFF **Confirm email** so users can sign up and immediately log in without requiring an email confirmation link.
5. In **Authentication → URL Configuration**, set **Site URL** (e.g. `http://localhost:8080` or your production domain `https://your-domain.com`) and add your callback URLs under **Redirect URLs** (e.g. `http://localhost:8080/update-password`, `https://your-domain.com/update-password`) to enable password resets.

<details>
<summary><b>View Database Components Initialized by the Script</b></summary>

The one-click setup script is fully idempotent and provisions the complete backend:

- **Custom Enums:** `app_role` (`admin`, `user`) and `response_status` (`pending`, `accepted`, `rejected`).
- **Core Relational Tables:** `profiles`, `user_roles`, `categories`, `category_access_requests`, `questions`, `voice_responses`, `transcriptions`, `transcription_locks`, `user_progress`, `user_activity_logs`, `site_content`, `feedback_questions`, `feedback_submissions`, `feedback_answers`, `password_reset_codes`.
- **Database Triggers:** Automated profile provisioning hook on `auth.users` (`handle_new_user`) and anonymous pseudonym generator (`set_profile_pseudonym`).
- **Stored Procedures (RPCs):** `has_role`, atomic locking procedure `claim_random_transcription`, `release_transcription_lock`, `get_question_counts`, `get_admin_chart_data`, and `get_transcription_stats`.
- **Row-Level Security (RLS) & Grants:** Enforced access boundaries with grants to `authenticated`, `anon`, and `service_role`.
- **Storage Buckets:** `voice-recordings` (public audio streaming) and `images` (question illustrations).
- **Starter Seed Data:** Default categories (_General Health_, _Nutrition_, _Maternal Health_), sample health prompts, rating questions, and default site content keys (`consent_form`, `privacy_policy`).

> **Upgrading an existing database?** If you have an existing database instance from a previous version, run [`supabase/migrations/add_site_content.sql`](supabase/migrations/add_site_content.sql) in your Supabase SQL Editor to add the `site_content` table, RLS policies, and seed rows without recreating your database.

</details>

### Database Tests (RLS & Claim Locking)

The repository includes pgTAP database tests in `supabase/tests/rls_and_claim.sql` covering:

- Row-Level Security (RLS) isolation on `voice_responses`
- Privilege-escalation protection on `user_roles`
- Transcriber approval gating on `claim_random_transcription()`
- Exclusive expiring lock assignment across approved transcribers (including non-`supabase.co` storage URLs)

Run them locally against your Supabase Docker instance (also executed automatically in CI):

````bash
supabase db reset
supabase test db

### 4. Configure Environment

Copy the example environment file:

```bash
cp .env.example .env
````

Retrieve your **Project URL** and **anon/public key** from your Supabase Dashboard (**Project Settings → API**), and add them to `.env`:

```env
VITE_SUPABASE_URL="https://your-project-id.supabase.co"
VITE_SUPABASE_PUBLISHABLE_KEY="your-anon-public-key"
VITE_SUPABASE_PROJECT_ID="your-project-id"

# Base application URL (used for password reset redirects)
VITE_SITE_URL="http://localhost:8080"
# (Optional) Explicit redirect override:
# VITE_RESET_PASSWORD_REDIRECT_URL="http://localhost:8080/update-password"
```

### 5. Run the Dev Server

```bash
npm run dev
```

Open **`http://localhost:8080`** in your browser.

### 6. Create Your First Admin Account

1. Register an account at `http://localhost:8080/signup`.
2. In your Supabase **SQL Editor**, run the following query to promote your account:

```sql
UPDATE public.profiles SET verified = true WHERE email = 'your-email@example.com';

INSERT INTO public.user_roles (user_id, role)
SELECT id, 'admin'::app_role FROM auth.users WHERE email = 'your-email@example.com'
ON CONFLICT (user_id, role) DO NOTHING;
```

3. Sign in to access the **Admin Dashboard** (`/admin`).

### 7. Verify Installation

In the app, navigate to **Admin Panel → Tests** tab and click **Run all tests**. All test suites (Smoke, Auth, RLS, Storage, and RPC) will run automated checks and display green checkmarks.

### 8. Customizing Platform Content (Consent Form & Privacy Policy)

JasinaHub allows administrators to customize both the **Data Collection Consent Form** and the **Privacy Policy** directly from the UI without modifying code or redeploying:

1. Log in with an administrator account and navigate to **Admin Panel (`/admin`) → Content** tab (`FileEdit` icon in the sidebar).
2. Choose the sub-tab for the document you want to edit:
   - **Consent Form:** Displayed to volunteers before they begin recording responses. Explain your specific project, data handling, and participant rights.
   - **Privacy Policy:** Rendered at `/privacy-policy`. Detail your institution's data collection, storage retention, and participant rights.
3. Edit the **Document Title** and write the body text using **Markdown** formatting (headings `#`, lists `-`, bold `**`, links `[text](url)`, etc.). Use the **Preview** tab to check formatting in real-time.
4. Click **Save Changes**. The updated copy is saved to the `public.site_content` table in Supabase and takes effect immediately across the app.
5. If the database entries are empty or not yet configured, the platform automatically falls back to sensible built-in defaults (DSAIL Kikuyu Speech study template and standard retention policy).

### 9. Audio Recording & Microphone Setup Considerations

When testing or deploying JasinaHub for speech data collection:

- **Native Supabase Storage:**
  - All voice submissions are uploaded directly to the Supabase Storage bucket `voice-recordings` at `{user_id}/{question_id}_{timestamp}.webm`.
  - The bucket is automatically provisioned and configured with public streaming access by `setup_complete.sql`.
  - No Google Cloud Console, Google Identity Services (GIS), or Google Drive API credentials are required.

- **Microphone Permissions & Secure Context:**
  - Modern web browsers enforce strict security for audio recording (`navigator.mediaDevices.getUserMedia`). Audio capture is **only permitted in a Secure Context** (`https://` or `http://localhost`).
  - **Local Mobile Testing:** When testing on physical mobile phones over a local Wi-Fi network (e.g. `http://192.168.1.X:8080`), mobile browsers flag the plain IP address as an insecure context and block microphone access without showing a permission prompt.
    - _Recommended solutions for local mobile testing:_
      - **Android USB Debugging:** Connect via USB and run `adb reverse tcp:8080 tcp:8080`, then open `http://localhost:8080` in Chrome on Android.
      - **HTTPS Tunnel:** Use Cloudflare Tunnels (`cloudflared tunnel --url http://localhost:8080`) or ngrok to access via a secure `https://` URL.
      - **Production Deploy:** Deploy to Vercel or Netlify, where HTTPS is automatic.
  - The recording component includes intelligent constraint fallbacks (falls back from advanced noise suppression/echo cancellation to basic audio if unsupported by the hardware) and actionable on-screen guidance if permissions are denied.

---

## Deployment

Once your application is running locally and your Supabase project is configured, you can deploy JasinaHub to static hosting platforms such as Vercel or Netlify.

### 1. Pre-Deployment Preparation

- Ensure all local code changes are committed and pushed to your **forked** GitHub repository (`https://github.com/<your-username>/JasinaHub`).
- Verify that your Supabase database has been initialized using [`supabase/setup_complete.sql`](supabase/setup_complete.sql).
- Have your Supabase credentials ready (`VITE_SUPABASE_URL`, `VITE_SUPABASE_PUBLISHABLE_KEY`, and `VITE_SUPABASE_PROJECT_ID`).

### 2. Deploying to Vercel

Vercel provides native support for Vite applications. Single-page application rewrites are pre-configured in `vercel.json` to prevent 404 errors on page reload.

#### Using the Vercel Dashboard

1. Sign in to [vercel.com](https://vercel.com) and click **Add New... > Project**.
2. Select your **forked** `JasinaHub` GitHub repository (`<your-username>/JasinaHub`).
3. Configure the build settings (Vite is automatically detected):
   - **Framework Preset:** Vite
   - **Build Command:** `npm run build`
   - **Output Directory:** `dist`
4. Expand the **Environment Variables** section and add the following keys:
   - `VITE_SUPABASE_URL`: Your Supabase Project URL
   - `VITE_SUPABASE_PUBLISHABLE_KEY`: Your Supabase anon public API key
   - `VITE_SUPABASE_PROJECT_ID`: Your Supabase project reference ID
5. Click **Deploy**.

Deploying from your fork ensures that Vercel automatically deploys updates whenever you push commits to your repository (`origin`), without affecting the parent repository.

#### Using the Vercel CLI (Alternative)

```bash
npm install -g vercel
vercel
```

Follow the interactive prompts and supply the environment variables in project settings.

### 3. Deploying to Netlify

Netlify single-page routing is pre-configured via `public/_redirects` to route all page requests to `/index.html`.

#### Using the Netlify Dashboard

1. Sign in to [netlify.com](https://netlify.com) and click **Add new site > Import an existing project**.
2. Connect to your Git provider and select your **forked** `JasinaHub` repository.
3. Configure the build and deploy settings:
   - **Base directory:** Leave blank
   - **Build command:** `npm run build`
   - **Publish directory:** `dist`
4. Under **Environment variables**, click **Add a variable** and define:
   - `VITE_SUPABASE_URL`
   - `VITE_SUPABASE_PUBLISHABLE_KEY`
   - `VITE_SUPABASE_PROJECT_ID`
5. Click **Deploy JasinaHub**.

Any subsequent commits pushed to your fork's production branch will trigger automated Netlify deployments.

#### Using the Netlify CLI (Alternative)

```bash
npm install -g netlify-cli
netlify init
netlify deploy --prod
```

### 4. Supabase Auth Redirect Configuration

After your site is deployed, configure Supabase to handle authentication redirects for your production domain:

1. Open your [Supabase Dashboard](https://supabase.com/dashboard) and select your project.
2. Navigate to **Authentication > URL Configuration**.
3. Set the **Site URL** to your production domain (e.g., `https://your-app.vercel.app` or `https://your-app.netlify.app`).
4. Under **Redirect URLs**, add wildcard patterns for your domain:
   - `https://your-app.vercel.app/**`
   - `https://your-app.netlify.app/**`
5. Click **Save**.

---

## Architecture & Database

JasinaHub uses a 3-tier architecture with PostgREST data APIs, Supabase Auth, and Row-Level Security:

```mermaid
flowchart LR
  Client["React PWA (Vite + TS)"]
  Gateway["Supabase Gateway\n(Auth, PostgREST, Storage)"]
  Database[("PostgreSQL\n(Tables, Triggers, RLS, RPCs)")]
  Storage[("Storage Buckets\n(voice-recordings, images)")]

  Client --> Gateway
  Gateway --> Database
  Gateway --> Storage
```

### Technical Deep Dives (Expand to View)

<details>
<summary><b>Relational Entity-Relationship Diagram (ERD)</b></summary>

```mermaid
erDiagram
  profiles {
    uuid id PK
    text email
    text first_name
    text last_name
    text pseudonym
    text dialect
    bool verified
    bool transcription_approved
    bool voice_recording_consent
  }

  categories {
    uuid id PK
    text name
    text description
  }

  questions {
    uuid id PK
    uuid category_id FK
    text question_text
    int order_index
  }

  voice_responses {
    uuid id PK
    uuid user_id FK
    uuid question_id FK
    text audio_file_url
    enum status
  }

  transcriptions {
    uuid id PK
    uuid voice_response_id FK
    uuid user_id FK
    text transcription_text
    text status
  }

  transcription_locks {
    uuid id PK
    uuid voice_response_id FK
    uuid user_id FK
    timestamp expires_at
  }

  user_roles {
    uuid id PK
    uuid user_id FK
    enum role
  }

  user_progress {
    uuid id PK
    uuid user_id FK
    uuid category_id FK
    int completed_questions
  }

  profiles ||--o{ voice_responses : "records"
  profiles ||--o{ transcriptions : "transcribes"
  profiles ||--o{ user_roles : "has"
  profiles ||--o{ user_progress : "tracks"

  site_content {
    uuid id PK
    text key UK
    text title
    text content_md
    timestamptz updated_at
    uuid updated_by FK
  }

  profiles ||--o{ site_content : "authors"
  categories ||--o{ questions : "contains"
  questions ||--o{ voice_responses : "answered_by"
  voice_responses ||--o{ transcriptions : "transcribed_in"
  voice_responses ||--o| transcription_locks : "locked_by"
```

</details>

<details>
<summary><b>Behavioral Sequence Diagrams (Recording & Lock Pipelines)</b></summary>

#### Voice Recording Pipeline

```mermaid
sequenceDiagram
  participant Vol as Volunteer
  participant UI as React PWA
  participant IDB as IndexedDB
  participant Store as Storage Bucket
  participant DB as PostgreSQL

  Vol->>UI: Record response to prompt
  UI->>UI: MediaRecorder (WebM/Opus) + live waveform
  UI->>IDB: Save local backup (recordingStorage)
  Vol->>UI: Tap Submit
  UI->>Store: Upload audio blob (voice-recordings/)
  Store-->>UI: Return audio URL
  UI->>DB: INSERT voice_responses (status: pending)
  UI->>DB: UPDATE user_progress
  UI->>IDB: Clear local backup
  UI->>Vol: Success + Confetti animation
```

#### Atomic Transcription Claim Pipeline

```mermaid
sequenceDiagram
  participant Tr as Transcriber
  participant UI as React PWA
  participant DB as PostgreSQL
  participant Lock as transcription_locks

  Tr->>UI: Open Transcribe page
  UI->>DB: Call claim_random_transcription(user_id)
  DB->>DB: Clean up expired locks (expires_at < now)
  DB->>DB: SELECT random accepted, untranscribed response
  DB->>Lock: INSERT lock with 15-minute TTL
  DB-->>UI: Return audio URL + question prompt
  Tr->>UI: Listen to audio & enter verbatim text
  Tr->>UI: Submit transcription
  UI->>DB: INSERT into transcriptions
  UI->>DB: Call release_transcription_lock(user_id)
  DB->>Lock: DELETE lock
  UI->>Tr: Show success feedback
```

</details>

<details>
<summary><b>User Journey Maps (Volunteer, Transcriber, Admin)</b></summary>

```mermaid
journey
  title Volunteer Journey
  section Onboarding
    Visit landing page: 5: Volunteer
    Sign up & verify: 4: Volunteer
    Grant voice recording consent: 5: Volunteer
  section Recording
    Select category: 5: Volunteer
    Record prompt response: 4: Volunteer
    Submit audio: 5: Volunteer
    Track category completion: 5: Volunteer
```

```mermaid
journey
  title Transcriber Journey
  section Approval
    Sign up as transcriber: 4: Transcriber
    Receive admin approval: 5: Transcriber
  section Transcribing
    Claim random recording: 5: Transcriber
    Listen & transcribe: 4: Transcriber
    Submit transcription: 5: Transcriber
```

```mermaid
journey
  title Admin Journey
  section Moderation
    Review dashboard metrics: 5: Admin
    Accept or reject recordings: 4: Admin
    Approve new transcribers: 4: Admin
    Export paired ASR dataset (ZIP): 5: Admin
```

</details>

<details>
<summary><b>Core Database Tables & RPC Procedures</b></summary>

#### Primary Tables

- `profiles` — User demographics, consent timestamps, verification flags, and pseudonym (`JSN-XXXX`).
- `user_roles` — Role-based access control (`admin`, `user`).
- `categories` & `questions` — Thematic question groupings and prompts.
- `voice_responses` — Submitted audio files with 3-state moderation (`pending`, `accepted`, `rejected`).
- `transcriptions` & `transcription_locks` — Verbatim text entries and 15-minute concurrency claim locks.
- `user_progress` & `user_activity_logs` — Category completion counters and user audit trails.
- `site_content` — Configurable markdown content for informed consent forms and privacy policies.
- `feedback_*` — Dynamic user experience survey questions, submissions, and answers.

#### Core RPC Stored Procedures

- `claim_random_transcription(_user_id)` — Atomically claims untranscribed recordings with TTL lock.
- `release_transcription_lock(_user_id)` — Releases active claim locks.
- `has_role(_user_id, _role)` — Security definer function used inside RLS policies.
- `get_question_counts()` — Counts responses per question to retire prompts after 3 contributions.
- `get_admin_chart_data()` & `get_transcription_stats()` — Aggregated analytics for admin dashboards.

_For the complete schema, policies, and SQL code, see the [Database Guide](docs/DATABASE.md) and [`supabase/setup_complete.sql`](supabase/setup_complete.sql)._

</details>

---

## Project Structure

```
JasinaHub/
├── src/
│   ├── components/      # Domain components (Admin, Dashboard, Questions, VoiceRecording)
│   ├── hooks/           # Custom hooks (activity tracking, presence, haptics, gestures)
│   ├── integrations/    # Supabase client and auto-generated database types
│   ├── pages/           # Route views (Dashboard, Transcribe, Admin, Profile, Docs)
│   ├── services/        # Audio recorders and storage upload services
│   └── utils/           # Audio processing and IndexedDB offline recovery queue
├── supabase/
│   ├── setup_complete.sql  # 1-click idempotent SQL setup script for Supabase SQL Editor
│   ├── seed.sql            # Default categories and starter prompts
│   ├── migrations/         # Timestamped incremental migration files
│   └── functions/          # Deno Edge Functions (reset-password, migrate-drive-audio)
└── docs/                # Comprehensive architectural and reference documentation
```

---

## Documentation Index

Detailed guides are available in the [`docs/`](docs/) directory:

- [**Quick Start Guide**](QUICKSTART.md) — 5-minute setup overview.
- [**Database & Migrations Guide**](docs/DATABASE.md) — Detailed schema reference, RLS policies, and admin promotion.
- [**Architecture Guide**](docs/ARCHITECTURE.md) — System layers, state management, and offline queue design.
- [**API Reference**](docs/API.md) — PostgREST tables, RPC procedures, and storage buckets.
- [**In-App Testing**](docs/TESTING.md) — Test suites and diagnostic runner instructions.
- [**Deployment Guide**](docs/DEPLOYMENT.md) — Deploying to Vercel, Netlify, and Lovable Cloud.
- [**Troubleshooting**](docs/TROUBLESHOOTING.md) — Solutions for common connection and build errors.
- [**Contributing Guidelines**](CONTRIBUTING.md) — Branch conventions and PR workflows.

---

## Security & Privacy

- **Row-Level Security (RLS)**: Enforced across all tables in PostgreSQL.
- **Explicit Consent**: Consent recorded with UTC timestamp prior to any recording capture.
- **Anonymization**: Public exports identify volunteers by generated pseudonyms (`JSN-XXXX`) rather than personal identifiers.
- **Audio Protection**: Storage buckets use signed URLs and verified bucket policies.

---

## Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository.
2. Create your feature branch (`git checkout -b feature/amazing-feature`).
3. Commit your changes (`git commit -m 'feat: Add amazing feature'`).
4. Push to the branch (`git push origin feature/amazing-feature`).
5. Open a Pull Request.

---

Centre for Data Science and Artificial Intelligence (DSAIL), DeKUT © 2026
