# Dchosen Exam Practice (by Dchosen Edu Solutions)

Installable web app (works in any browser, installs on phones) with student login, progress analytics and a teacher dashboard.

## Set up
1. supabase.com: create a free project. SQL Editor: paste and run schema.sql.
2. Supabase, Authentication, Sign In / Providers, Email: turn OFF "Confirm email". Students sign up with their Gmail address and a password.
3. Supabase, Project Settings, API: copy the Project URL and the anon public key into config.js.
4. console.anthropic.com: create an API key and set a monthly spend limit.
5. Put this folder on GitHub, then in Cloudflare: Workers & Pages → Create application → Pages → Connect to Git.
6. Cloudflare Pages: open your project → Settings → Variables and Secrets. Add `SUPABASE_URL`, `SUPABASE_ANON_KEY`, optional `MODEL` (default `claude-haiku-5-5`) and `RATE_PER_MIN` (default 6). Add `ANTHROPIC_API_KEY` as an **encrypted Secret**. Set them for Production (and Preview if you test preview deployments), then redeploy.
7. This project uses a Cloudflare Pages Function at `functions/api/generate.js`, exposed as `POST /api/generate`. Keep the `functions` folder at the project root; Cloudflare Pages detects it automatically. For this plain static site, use the repository root as the project root, leave the build command blank, and set the build output directory to `.`.
8. Open your site, create your own account, then run the update line at the bottom of schema.sql to make it a teacher account.
9. Students open the site, create accounts, and install: Android shows "Install app"; on iPhone tap Share, Add to Home Screen.

## Notes
- Forgot password: reset it in Supabase, Authentication, Users.
- Teacher bank: Manage question bank (teacher only). Questions are saved in the database, shared across all devices.
- **AI-only question loading is supported:** students can choose AI-generated questions without any teacher-uploaded questions. They can also choose Teacher question bank or Both sources.
- AI questions are generated when the student starts an exam and require internet access. In Cloudflare Pages → Settings → Variables and Secrets, set `ANTHROPIC_API_KEY` as an encrypted Secret and configure `SUPABASE_URL` and `SUPABASE_ANON_KEY`, then redeploy. The Anthropic key must remain in Cloudflare Pages variables only; never put it in `config.js` or any browser-side file.
- If AI generation is unavailable, check the Cloudflare Pages Function logs and confirm the API key is valid and has available usage/billing.

## Optional: human check (stops fake sign-ups)
1. dash.cloudflare.com: free account, Turnstile, Add site. Copy the Site Key and the Secret Key.
2. Supabase: Authentication, Attack Protection (or Settings), enable CAPTCHA, choose Turnstile, paste the Secret Key, save.
3. Paste the Site Key into config.js as TURNSTILE_SITEKEY and redeploy. Do steps 2 and 3 together, or sign-in will break.

## Offline use and calculator
- Students tap "Save questions for offline use" once while online. Teacher questions then work without internet.
- Results taken offline are kept on the phone and upload automatically when the phone is back online.
- The app must be opened once online after each update so the phone saves the new version.
- A scientific calculator shows in Mathematics, Physics and Chemistry exams.

## JAMB combination mode
English Language plus three chosen subjects (Mathematics, Physics, Chemistry or Biology) in one timed session. Full mode follows the real UTME: 60 English and 40 questions each for the other three, in 2 hours. Short mode is 45 questions in 30 minutes. The result shows an estimated score out of 400. It uses your Teacher question bank.

## Topics
Run the topic SQL at the bottom of schema.sql, then optionally run topic-tagging.sql one subject at a time for a first-pass tagging. In Manage question bank you can set or change each question's topic, or paste questions with a line "Topic: Genetics and Heredity". Students then see "By topic" in My progress and can practise their weakest topic. The dashboard shows the weakest topics for the class.

## Pictures in questions
Run the "question pictures" SQL at the bottom of schema.sql. In Manage question bank, search for a question, tap Add picture and choose a photo or screenshot. The app shrinks it for phones. Students can tap a picture to enlarge it, and "Save questions for offline use" also saves pictures.

## Class quizzes (private quizzes for your own class)
Run class-quizzes.sql once in Supabase. Teachers: tap Quizzes, then New quiz, paste questions, and send the link to your students. Students open the link, log in, and take the timed quiz. Marking happens on the server and the questions are hidden from everyone without the link. Students see the correct answers after submitting, and you see every result under Quizzes, Results.

## Cloudflare deployment notes
- `functions/api/generate.js` is the server-side AI endpoint. Cloudflare Pages exposes it at `/api/generate`.
- Keep the `functions` directory at the repository root so Pages can detect it.
- Add `ANTHROPIC_API_KEY` as an encrypted Secret in Cloudflare. Do not put it in `config.js`, Git, or any browser-side file.
- The included per-user throttle is lightweight and isolate-local. For stronger global abuse protection at scale, add a Cloudflare rate-limiting rule or Durable Object.
- After adding or changing variables/secrets, redeploy the Pages project.
