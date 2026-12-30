import { getStore } from "@netlify/blobs";

const store = getStore("stranger-things-escape-room");
const QUESTIONS_KEY = "questions-v1";
const SETTINGS_KEY = "settings-v1";
const PASSWORD_KEY = "admin-password-v1";

function json(body, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "content-type": "application/json; charset=utf-8", "cache-control": "no-store" }
  });
}
async function readJson(key, fallback) {
  try { return (await store.get(key, { type: "json" })) ?? fallback; }
  catch { return fallback; }
}
function validRooms(rooms) {
  return Array.isArray(rooms) && rooms.length === 5 && rooms.every(room =>
    room && typeof room.name === "string" && Array.isArray(room.challenges) && room.challenges.length === 2 &&
    room.challenges.every(c => c && typeof c.q === "string" && Array.isArray(c.answers) && c.answers.length && typeof c.hint === "string" && typeof c.success === "string")
  );
}
export default async (request) => {
  if (request.method === "GET") {
    const [rooms, settings] = await Promise.all([
      readJson(QUESTIONS_KEY, null), readJson(SETTINGS_KEY, { meetingUrl: "" })
    ]);
    return json({ rooms, settings });
  }
  if (request.method !== "POST") return json({ error: "Method not allowed" }, 405);
  let body;
  try { body = await request.json(); } catch { return json({ error: "Invalid JSON" }, 400); }
  const configuredPassword = process.env.ADMIN_PASSWORD;
  if (!configuredPassword) return json({ error: "ADMIN_PASSWORD is not configured in Netlify environment variables." }, 503);
  const storedPassword = await readJson(PASSWORD_KEY, null);
  const expected = storedPassword?.value || configuredPassword;
  if (body.action === "verify") {
    return body.password === expected ? json({ ok: true }) : json({ error: "Incorrect passcode" }, 401);
  }
  if (body.password !== expected) return json({ error: "Incorrect passcode" }, 401);
  if (body.action === "saveQuestions") {
    if (!validRooms(body.rooms)) return json({ error: "Question data did not pass validation." }, 400);
    await store.setJSON(QUESTIONS_KEY, body.rooms);
    return json({ ok: true });
  }
  if (body.action === "saveSettings") {
    const url = String(body.settings?.meetingUrl || "").trim();
    if (url && !/^https:\/\//i.test(url)) return json({ error: "Meeting URL must start with https://" }, 400);
    const settings = { meetingUrl: url };
    await store.setJSON(SETTINGS_KEY, settings);
    return json({ ok: true, settings });
  }
  if (body.action === "changePassword") {
    const next = String(body.newPassword || "").trim();
    if (next.length < 10) return json({ error: "New passcode must be at least 10 characters." }, 400);
    await store.setJSON(PASSWORD_KEY, { value: next });
    return json({ ok: true });
  }
  return json({ error: "Unknown action" }, 400);
};
