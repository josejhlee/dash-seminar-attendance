# DASH Lab 세미나 출석부

Public attendance board for the DASH Lab seminar, hosted on GitHub Pages:
**https://josejhlee.github.io/dash-seminar-attendance/**

Anyone can view the board. Only signed-in **admins** can tick attendance or
edit the schedule.

## How the access control works

The page is static, so anything in its JavaScript is public — including the
Supabase anon key. That key is *designed* to be public. The actual enforcement
is **Row Level Security** in Postgres, which runs on Supabase's server:

| Who                        | Read | Write |
| -------------------------- | ---- | ----- |
| Logged-out visitor (`anon`) | yes  | no    |
| Signed-in admin (`authenticated`) | yes  | yes   |

Admin accounts are created by hand in the Supabase dashboard and public signup
is turned off — so "has an account" is the same thing as "is an admin".
Viewing source, editing the DOM, or calling the API directly does not get a
visitor a write: the database refuses it.

## Setup (once)

1. **Create the project.** Go to <https://supabase.com>, sign in with GitHub,
   and create a free project. Any region near you is fine.

2. **Create the table and policies.** In the dashboard open
   **SQL Editor → New query**, paste all of [`supabase-setup.sql`](supabase-setup.sql),
   and press **Run**.

3. **Turn off public signup.** **Authentication → Sign In / Providers → Email**:
   disable **Allow new users to sign up**, and disable **Confirm email** so the
   accounts you create work immediately. Save.

4. **Create the admin accounts.** **Authentication → Users → Add user →
   Create new user**. Enter an email and password, and tick
   *Auto Confirm User*. Repeat for each admin. These are the only people who
   will be able to check boxes.

5. **Wire the page to the project.** **Project Settings → Data API** (or
   *API Keys*) gives you the **Project URL** and the **anon / public** key.
   Put them into `index.html`, replacing the two placeholders:

   ```js
   const SUPABASE_URL      = "https://xxxxxxxx.supabase.co";
   const SUPABASE_ANON_KEY = "eyJhbGciOi...";
   ```

   Do **not** use the `service_role` key — that one bypasses RLS and must never
   ship in a web page.

6. **Publish.**

   ```bash
   git add -A && git commit -m "Connect Supabase" && git push
   ```

   GitHub Pages redeploys in about a minute.

Until step 5 is done the page runs in read-only preview mode and shows
"서버 미설정" in the toolbar, rather than breaking.

## Daily use

- **Viewers** just open the link. Checkboxes are greyed out.
- **Admins** click **관리자 로그인**, enter their email and password, and the
  checkboxes plus 일정 편집 / 초기화 buttons become active. The session is
  remembered on that device until they log out.
- Saves are automatic and debounced; the toolbar shows 저장 중… → 저장됨.
- Open viewer tabs refresh live when an admin makes a change.

## Notes and limits

- **Last write wins.** Attendance and schedule are each stored as one JSON
  blob. If two admins edit at the same moment, the later save overwrites the
  earlier one. With a couple of admins this is fine; it is the tradeoff for
  keeping the schema this simple.
- **Member names are public.** All 24 names and the presentation schedule are
  visible to anyone with the link, and are indexable by search engines. Making
  the repo private would also take the site offline, since GitHub Pages needs a
  public repo on the free plan.
- **Free tier pauses idle projects.** A Supabase free project is paused after
  about a week with no requests; the dashboard restores it in a click. Regular
  seminar use keeps it awake.
