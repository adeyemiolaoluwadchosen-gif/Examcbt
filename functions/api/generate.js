// Cloudflare Pages Function: POST /api/generate
// Keeps the Anthropic API key on the server. Never expose it in browser code.
const hits = new Map();
const STDS = ["WAEC", "NECO", "JAMB"];
const CLASSES = ["SS1", "SS2", "SS3", "SS1–SS3"];

function json(status, data) {
  return new Response(JSON.stringify(data), {
    status,
    headers: { "content-type": "application/json; charset=utf-8", "cache-control": "no-store" }
  });
}

export async function onRequestPost({ request, env }) {
  let body;
  try { body = await request.json(); } catch { return json(400, { error: "bad" }); }

  if (!env.SUPABASE_URL || !env.SUPABASE_ANON_KEY || !env.ANTHROPIC_API_KEY) {
    return json(503, { error: "configuration" });
  }

  let user;
  try {
    const response = await fetch(`${env.SUPABASE_URL}/auth/v1/user`, {
      headers: {
        apikey: env.SUPABASE_ANON_KEY,
        authorization: request.headers.get("authorization") || ""
      }
    });
    if (!response.ok) return json(401, { error: "login" });
    user = await response.json();
  } catch {
    return json(401, { error: "login" });
  }

  // Lightweight per-isolate throttle. For strict global quotas, add a Cloudflare
  // rate-limiting rule or Durable Object before public high-volume use.
  const now = Date.now();
  const recent = (hits.get(user.id) || []).filter(t => now - t < 60000);
  if (recent.length >= Number(env.RATE_PER_MIN || 6)) return json(429, { error: "rate" });
  recent.push(now);
  hits.set(user.id, recent);

  const subject = String(body.subj || "").slice(0, 60);
  const count = Math.min(10, Math.max(1, parseInt(body.k, 10) || 10));
  if (!subject || !STDS.includes(body.std) || !CLASSES.includes(body.cls)) {
    return json(400, { error: "bad" });
  }
  const seen = String(body.seen || "").slice(0, 1500);
  const topic = String(body.topic || "").slice(0, 80);
  const level = body.cls === "SS1–SS3"
    ? "the full SS1 to SS3 senior secondary syllabus (mix topics from all three years)"
    : `${body.cls} topics from the Nigerian senior secondary curriculum (NERDC)`;
  const style = body.std === "JAMB"
    ? "JAMB UTME style: concise, application-focused, some calculation and tricky distractors."
    : body.std === "NECO"
    ? "NECO SSCE style: curriculum-based, clear and direct with some application."
    : "WAEC WASSCE style: curriculum-based, clear wording, mix of recall and application.";

  const prompt = `You are an experienced Nigerian secondary school examiner. Write ${count} NEW multiple-choice questions for ${subject}.
Level: ${level}.${topic ? " Topic focus: " + topic + "." : ""}
Style: ${body.std} objective papers. ${style}
Rules: original questions in the style of past papers, not copied. Exactly 4 options each, one correct. Spread topics widely, vary difficulty, use Nigerian context where natural. Correct answer position must vary. Write chemical formulas and powers with this notation: H_2O, SO_4^{2-}, x^2, 10^{-3}. Do not use LaTeX or dollar signs. Avoid repeating these: ${seen || "none"}. Random seed ${crypto.randomUUID().slice(0, 8)}.
Return ONLY a JSON array, no markdown: [{"q":"question","o":["opt1","opt2","opt3","opt4"],"a":0,"e":"one-sentence explanation"}] where a is the index (0-3) of the correct option.`;

  try {
    const response = await fetch("https://api.anthropic.com/v1/messages", {
      method: "POST",
      headers: {
        "x-api-key": env.ANTHROPIC_API_KEY,
        "anthropic-version": "2023-06-01",
        "content-type": "application/json"
      },
      body: JSON.stringify({
        model: env.MODEL || "claude-haiku-5-5",
        max_tokens: 3500,
        messages: [{ role: "user", content: prompt }]
      })
    });
    if (!response.ok) return json(502, { error: "upstream" });
    const result = await response.json();
    const text = (result.content || []).filter(x => x.type === "text").map(x => x.text).join("");
    return json(200, { text });
  } catch {
    return json(502, { error: "upstream" });
  }
}

export async function onRequest({ request }) {
  if (request.method !== "POST") return json(405, { error: "method" });
  return json(405, { error: "method" });
}
