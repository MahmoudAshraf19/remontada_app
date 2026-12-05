import { requireUser } from "../_shared/auth.ts";
import { db, json } from "../_shared/db.ts";

Deno.serve(async (req: Request) => {
  try {
    const uid = await requireUser(req);
    const { venue_id, start, hours: h } = await req.json();
    const hours = Math.min(Math.max(Number(h ?? 1), 1), 4);

    const { data: venue } = await db.from("venues")
      .select("price_per_hour,is_active").eq("id", venue_id).single();
    if (!venue?.is_active) return json({ error: "venue_not_found" }, 404);

    const s = new Date(start);
    if (isNaN(s.getTime()) || s.getTime() < Date.now()) {
      return json({ error: "invalid_time" }, 400);
    }
    const e = new Date(s.getTime() + hours * 3600_000);

    // حرّر أي حجز pending منتهي قبل المحاولة
    await db.from("bookings").update({ status: "expired" })
      .eq("status", "pending").lt("expires_at", new Date().toISOString());

    const { data, error } = await db.from("bookings").insert({
      venue_id,
      player_uid: uid,
      time_range: `[${s.toISOString()},${e.toISOString()})`,
      total_price: Number(venue.price_per_hour) * hours,
      expires_at: new Date(Date.now() + 10 * 60_000).toISOString(),
    }).select().single();

    if (error?.code === "23P01") return json({ error: "slot_taken" }, 409);
    if (error) return json({ error: error.message }, 400);
    return json(data, 201);
  } catch (e) {
    if (e instanceof Response) return e;
    return json({ error: "server_error" }, 500);
  }
});
