# Assistant AI Owner — setup

This implementation keeps the OpenAI API key on the Supabase server. Never put the key in `index.html`, browser storage, or a public GitHub file.

## 1. Apply the database migration

Open the Supabase project SQL Editor and run the complete SQL in:

`supabase/migrations/202612230001_owner_ai.sql`

Run these migrations in order in the Supabase SQL Editor:\n\n1. `supabase/migrations/202612230001_owner_ai.sql` — private OWNER conversation and message history.\n2. `supabase/migrations/202612230002_owner_ai_operations.sql` — company profile, executive work queue, and OWNER approval register.\n\nAll three operational tables use Row Level Security so an authenticated OWNER can access only their own records.

## 2. Add the server-side AI secret

In Supabase Dashboard, open **Project Settings → Edge Functions → Secrets** (the exact menu label may vary) and add:

- `OPENAI_API_KEY` = your OpenAI API key
- `OPENAI_MODEL` = `gpt-6.3-astra` (optional; this is the default in the function)

Do not share the API key in chat or commit it to GitHub.

## 3. Deploy the Edge Function

Deploy the function named `owner-assistant` from:

`supabase/functions/owner-assistant/index.ts`

The function must keep JWT verification enabled. It checks the signed-in user's `profiles.role` and only permits `owner`.

With Supabase CLI, from the repository folder:

```bash
supabase login
supabase link --project-ref yoafwzpfctdazejqigej
supabase db push
supabase secrets set OPENAI_API_KEY=your_key_here OPENAI_MODEL=gpt-6.3-astra
supabase functions deploy owner-assistant
```

## 4. Verify

1. Sign in to LB INTELLIGENCE with the OWNER account.
2. Open **Assistant AI Owner**.
3. Send a short test instruction, for example: `Buat tiga prioritas utama LB INTELLIGENCE untuk minggu ini.`
4. Confirm the assistant responds and the conversation appears in its history.

If the function is not deployed or the migration is not applied, the UI will show a setup or connection error; it will not fake an AI response.

## Current scope

The Assistant AI Owner can reason over the company context and persist conversations. It does not yet execute payments, publish content, alter business data, or dispatch work to divisions. Those capabilities must be implemented as separate permission-checked tools with OWNER approval gates.


## Assistant AI Owner — executive operating foundation

The second migration adds:

- `owner_ai_company_profile`: company vision, primary business goal, target market, revenue target, operating budget, and constraints.
- `owner_ai_work_items`: proposed work and progress statuses for division-level execution.
- `owner_ai_approvals`: explicit OWNER approval records for sensitive or external actions.

The Edge Function now attempts to load the company profile, open work items, and pending approvals and provides that real database context to the model. If the second migration has not yet been applied, the conversational assistant can still respond using its default company context.

**Important current limitation:** the model can analyze and propose plans, but it cannot yet create work items, approve actions, publish content, spend money, or execute division tasks. Those actions must be implemented as separately permission-checked tools with an OWNER approval flow. A conversation response is not proof that work was executed.
