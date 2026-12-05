import { requireUser } from "../_shared/auth.ts";
import { db, json } from "../_shared/db.ts";

Deno.serve(async (req: Request) => {
  try {
    const uid = await requireUser(req);
    const { full_name, phone, role, fcm_token } = await req.json();
    const row: Record<string, unknown> = { firebase_uid: uid };
    if (full_name !== undefined) row.full_name = full_name;
    if (phone !== undefined) row.phone = phone;
    if (fcm_token !== undefined) row.fcm_token = fcm_token;
    if (role === "owner" || role === "player") row.role = role;
    const { error } = await db.from("profiles").upsert(row);
    if (error) return json({ error: error.message }, 400);
    return json({ ok: true });
  } catch (e) {
    if (e instanceof Response) return e;
    return json({ error: "server_error" }, 500);
  }
});