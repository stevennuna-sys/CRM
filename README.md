# BuildBase Vendor CRM

A lightweight internal vendor intelligence system for real estate developers and construction contractors. The initial implementation includes a responsive dashboard, searchable vendor directory, detailed vendor profiles, project/compliance placeholders, and a Supabase-ready multi-organization schema.

## Stack

- Next.js App Router and strict TypeScript
- React Server Components by default
- Supabase Postgres, Auth, Storage, and Row Level Security
- Plain responsive CSS with no runtime styling dependency

## Local setup

1. Install Node.js 20 or newer.
2. Copy `.env.example` to `.env.local` and add the public URL and anon key for a Supabase project.
3. Install packages with `npm install`.
4. Apply `supabase/migrations/202608200001_initial_schema.sql` through the Supabase CLI.
5. Start the application with `npm run dev`.

The current interface uses representative fixture data in `src/lib/data.ts` so the product can be reviewed before authentication and live queries are connected.

## Database and security

The migration establishes organization-scoped vendors, contacts, trades, projects, notes, ratings, favourites, private documents, and audit events. Every exposed table has RLS enabled. Helper functions derive organization and role from the authenticated profile rather than browser input.

Uploaded files use the private `vendor-documents` bucket and must follow this object-key pattern:

```text
<organization-id>/<vendor-id>/<random-id>-<sanitized-file-name>
```

The service-role key must only be used in trusted server-only administration code and is intentionally absent from `.env.example`.

## First administrator

Create the organization and invited Auth user through a trusted administrative process, then insert a matching `profiles` row with the `admin` role. Never expose this bootstrap operation as a public endpoint. Before launch, implement a server-only invitation workflow and prevent deactivation of the final active administrator.

## Commands

```bash
npm run dev
npm run typecheck
npm run lint
npm run build
```

## Delivery status

This first phase provides the product shell and database foundation. Before production use, connect the UI to Supabase SSR authentication and live queries, implement server-authorized mutations, add RLS integration tests, and complete the invitation, import/export, document review, and audit workflows.
