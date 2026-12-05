import { requireUser } from "../_shared/auth.ts";
import { db, json } from "../_shared/db.ts";

Deno.serve(async (req: Request) => {
  try {
    const uid = await requireUser(req);
    const { data: p } = await db.from("profiles").select("role").eq("firebase_uid", uid).single();
    if (p?.role !== "owner") return json({ error: "owners_only" }, 403);

    const b = await req.json();
    const row = {
      owner_uid: uid, name: b.name, sport: b.sport, city: b.city, area: b.area,
      address: b.address, lat: b.lat, lng: b.lng,
      price_per_hour: b.price_per_hour, open_hour: b.open_hour ?? 8,
      close_hour: b.close_hour ?? 24, images: b.images ?? [],
    };
    if (b.id) {
      const { data, error } = await db.from("venues").update(row)
        .eq("id", b.id).eq("owner_uid", uid).select().single();
      return error ? json({ error: error.message }, 400) : json(data);
    }
    const { data, error } = await db.from("venues").insert(row).select().single();
    return error ? json({ error: error.message }, 400) : json(data);
  } catch (e) {
    if (e instanceof Response) return e;
    return json({ error: "server_error" }, 500);
  }
});