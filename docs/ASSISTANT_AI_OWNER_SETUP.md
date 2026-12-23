# Assistant AI Owner — setup

This implementation keeps the OpenAI API key on the Supabase server. Never put the key in `index.html`, browser storage, or a public GitHub file.

## 1. Apply the database migration

Open the Supabase project SQL Editor and run the complete SQL in:

`supabase/migrations/202612230001_owner_ai.sql`

This creates private OWNER conversation and message tables with Row Level Security.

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
