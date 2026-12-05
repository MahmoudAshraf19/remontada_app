import { requireUser } from "../_shared/auth.ts";
import { db, json } from "../_shared/db.ts";

interface BookingSlot {
  time_range: string;
  status: string;
  expires_at: string | null;
}

Deno.serve(async (req: Request) => {
  try {
    await requireUser(req);
    const { venue_id, from, to } = await req.json();
    const { data, error } = await db.from("bookings")
      .select("time_range,status,expires_at")
      .eq("venue_id", venue_id)
      .in("status", ["pending", "confirmed"])
      .filter("time_range", "ov", `[${from},${to})`);
    if (error) return json({ error: error.message }, 400);
    const now = Date.now();
    const busy = (data as BookingSlot[]).filter((b: BookingSlot) =>
      b.status === "confirmed" || (b.expires_at && new Date(b.expires_at).getTime() > now)
    ).map((b: BookingSlot) => b.time_range);
    return json({ busy });
  } catch (e) {
    if (e instanceof Response) return e;
    return json({ error: "server_error" }, 500);
  }
});