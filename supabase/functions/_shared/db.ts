import { createClient } from "npm:@supabase/supabase-js@2";

export const db = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
);

export const json = (data: unknown, status = 200) =>
    new Response(JSON.stringify(data), {
        status, headers: { "Content-Type": "application/json" },
    });