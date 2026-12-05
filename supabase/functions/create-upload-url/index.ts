import { requireUser } from "../_shared/auth.ts";
import { db, json } from "../_shared/db.ts";

Deno.serve(async (req: Request) => {
  try {
    const uid = await requireUser(req);
    const { venue_id } = await req.json();
    const { data: v } = await db.from("venues").select("id")
      .eq("id", venue_id).eq("owner_uid", uid).single();
    if (!v) return json({ error: "forbidden" }, 403);

    const path = `${venue_id}/${crypto.randomUUID()}.jpg`;
    const { data, error } = await db.storage.from("venue-images")
      .createSignedUploadUrl(path);
    if (error) return json({ error: error.message }, 400);
    return json({ path, token: data.token });
  } catch (e) {
    if (e instanceof Response) return e;
    return json({ error: "server_error" }, 500);
  }
});
