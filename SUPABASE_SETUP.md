# Supabase setup for SalahLock

## 1. Create the `users` table

In [Supabase Dashboard](https://supabase.com/dashboard) → your project → **SQL Editor**, run the full script:

**`supabase.schema`** (project root — complete schema, sections 1–17)

Legacy (optional): `supabase/migrations/001_users_table.sql`

This creates:

- `public.users` — profile per auth user (`id`, `email`, `full_name`, `phone`, `city`, `avatar_url`, timestamps)
- Row Level Security (users can only read/update their own row)
- Trigger on `auth.users` to auto-insert a profile on signup

## 2. Auth settings

**Authentication → Providers → Email**

- Enable Email provider
- **For testing (fixes “email rate limit exceeded” on signup):** turn **OFF** → **Confirm email**
  - No confirmation email = almost no rate limit during dev
- For production: turn **Confirm email** back **ON**

**Authentication → Rate Limits**

- Built-in Supabase email is very low (~**2 auth emails per hour** per project)
- You cannot remove it completely on free SMTP; you can:
  - Wait **1 hour** after too many sign-up / reset attempts
  - Increase limits under **Rate limits** (e.g. emails sent) if your plan allows
  - Use **custom SMTP** (Resend, SendGrid, etc.) in **Authentication → SMTP** for higher limits

**Authentication → URL configuration** (if using password reset)

- Add your app redirect URL if you use deep links later

### “email rate limit exceeded” quick fix

1. Dashboard → **Authentication** → **Providers** → **Email** → **Confirm email = OFF** → Save  
2. Wait 1 hour OR use a **new email** for the next signup test  
3. Try **Create account** again in the app  
4. Optional: **Authentication → Rate Limits** → raise **Email sent** if available on your project

## 3. App credentials

Configured in `lib/db/core/supabase_config.dart`.

For production, prefer:

```bash
flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
```

## 4. Test flow

1. Sign up with name, email, password
2. Check **Table Editor → users** for a new row
3. Log out from Profile → Log in again
4. Edit profile → updates `users` in Supabase

## 5. Schema sections (if you already ran an older version)

Run only the blocks you are missing from `supabase.schema`:

| Section | Contents |
|--------|----------|
| 12 | Notification settings, achievements, insights, prayer prefs |
| 13 | `adhan_tone`, `islamic_events`, prayer history |
| 14 | Saved duas, Ramadan fasting |
| 15 | Prayer reflections |
| 16 | Extra Islamic events, `get_fasting_days` |
| 17 | `backfill_all_existing_users()` for old accounts |

After new sections, run once:

```sql
select public.backfill_all_existing_users();
```
