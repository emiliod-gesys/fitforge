import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "jsr:@supabase/supabase-js@2";

const BUCKET = "feed-media";
const BATCH_SIZE = 100;
const MAX_BATCHES = 20;

Deno.serve(async (req: Request) => {
  if (req.method !== "POST") {
    return json({ error: "method_not_allowed" }, 405);
  }

  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (!supabaseUrl || !serviceRoleKey) {
    return json({ error: "server_misconfigured" }, 500);
  }

  const admin = createClient(supabaseUrl, serviceRoleKey, {
    auth: { persistSession: false },
  });

  const token = (req.headers.get("Authorization") ?? "")
    .replace(/^Bearer\s+/i, "")
    .trim();
  const { data: allowed, error: authError } = await admin.rpc(
    "check_feed_media_cleanup_token",
    { p_token: token },
  );
  if (authError || allowed !== true) {
    return json({ error: "unauthorized" }, 401);
  }

  let removed = 0;
  for (let batch = 0; batch < MAX_BATCHES; batch++) {
    const { data: rows, error: readError } = await admin
      .from("feed_media_trash")
      .select("object_path")
      .order("queued_at", { ascending: true })
      .limit(BATCH_SIZE);
    if (readError) {
      console.error("read trash failed", readError);
      return json({ error: "read_failed", removed }, 500);
    }

    const paths = (rows ?? []).map((row) => row.object_path as string);
    if (paths.length === 0) break;

    // Storage ignora las rutas que ya no existen, así que la fila se puede soltar igual.
    const { error: removeError } = await admin.storage.from(BUCKET).remove(paths);
    if (removeError) {
      console.error("storage remove failed", removeError);
      return json({ error: "remove_failed", removed }, 500);
    }

    const { error: forgetError } = await admin
      .from("feed_media_trash")
      .delete()
      .in("object_path", paths);
    if (forgetError) {
      console.error("forget trash failed", forgetError);
      return json({ error: "forget_failed", removed }, 500);
    }

    removed += paths.length;
    if (paths.length < BATCH_SIZE) break;
  }

  return json({ ok: true, removed }, 200);
});

function json(body: Record<string, unknown>, status: number): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}
