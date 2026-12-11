import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "jsr:@supabase/supabase-js@2";

const HEAVY_TASKS = new Set([
  "coach_chat",
  "routine_gen",
  "program_gen",
  "weekly_review",
  "meal_plan",
  "pantry_recipe",
  "food_vision",
  "food_revision",
  "body_vision",
]);

function resolveOpenAiModel(task: string): string {
  if (HEAVY_TASKS.has(task)) return "gpt-4o";
  return "gpt-4o-mini";
}

function resolveVisionModel(task: string): string {
  return task === "food_vision" ? "gpt-4.1" : "gpt-4o";
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", {
      headers: {
        "Access-Control-Allow-Origin": "*",
        "Access-Control-Allow-Headers":
          "authorization, x-client-info, apikey, content-type",
      },
    });
  }

  if (req.method !== "POST") {
    return json({ error: "method_not_allowed" }, 405);
  }

  const authHeader = req.headers.get("Authorization");
  if (!authHeader?.startsWith("Bearer ")) {
    return json({ error: "unauthorized" }, 401);
  }

  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  const anonKey = Deno.env.get("SUPABASE_ANON_KEY");
  const openAiKey = Deno.env.get("OPENAI_API_KEY");

  if (!supabaseUrl || !anonKey) {
    return json({ error: "server_misconfigured" }, 500);
  }

  if (!openAiKey || openAiKey.trim().length === 0) {
    // An unread multi-MB photo body stalls the reply until the client times out.
    await req.arrayBuffer().catch(() => null);
    return json({ error: "proxy_not_configured" }, 503);
  }

  const userClient = createClient(supabaseUrl, anonKey, {
    global: { headers: { Authorization: authHeader } },
  });

  const {
    data: { user },
    error: userError,
  } = await userClient.auth.getUser();

  if (userError || !user) {
    return json({ error: "unauthorized" }, 401);
  }

  let body: Record<string, unknown>;
  try {
    body = await req.json();
  } catch {
    return json({ error: "invalid_body" }, 400);
  }

  const kind = String(body.kind ?? "chat");
  const task = String(body.task ?? "coach_chat");

  if (kind === "transcribe") {
    const audioBase64 = String(body.audio_base64 ?? "");
    const extension = String(body.extension ?? "m4a");
    const requested = String(body.language ?? "").toLowerCase();
    const language = requested === "en" || requested === "es" ? requested : "";
    const prompt = String(body.prompt ?? "");
    if (!audioBase64) {
      return json({ error: "missing_audio" }, 400);
    }

    const binaryStr = atob(audioBase64);
    const bytes = new Uint8Array(binaryStr.length);
    for (let i = 0; i < binaryStr.length; i++) {
      bytes[i] = binaryStr.charCodeAt(i);
    }

    for (const model of ["gpt-4o-mini-transcribe", "whisper-1"]) {
      const form = new FormData();
      form.append("model", model);
      if (language) form.append("language", language);
      if (prompt) form.append("prompt", prompt);
      form.append(
        "file",
        new Blob([bytes], { type: `audio/${extension}` }),
        `voice.${extension}`,
      );

      const resp = await fetch("https://api.openai.com/v1/audio/transcriptions", {
        method: "POST",
        headers: { Authorization: `Bearer ${openAiKey}` },
        body: form,
      });

      if (resp.ok) {
        const parsed = await resp.json();
        return json({ text: String(parsed?.text ?? "").trim(), model }, 200);
      }
    }

    return json({ error: "transcription_failed" }, 502);
  }

  if (kind === "vision") {
    const imageBase64 = String(body.image_base64 ?? "");
    const prompt = String(body.prompt ?? "");
    const jsonMode = Boolean(body.json_mode ?? false);
    if (!imageBase64 || !prompt) {
      return json({ error: "missing_vision_input" }, 400);
    }

    const visionModel = resolveVisionModel(task);
    const payload: Record<string, unknown> = {
      model: visionModel,
      messages: [
        {
          role: "user",
          content: [
            { type: "text", text: prompt },
            {
              type: "image_url",
              image_url: { url: `data:image/jpeg;base64,${imageBase64}` },
            },
          ],
        },
      ],
      max_tokens: Number(body.max_tokens ?? 1400),
      temperature: Number(body.temperature ?? 0.1),
    };
    if (jsonMode) {
      payload.response_format = { type: "json_object" };
    }

    const resp = await fetch("https://api.openai.com/v1/chat/completions", {
      method: "POST",
      headers: {
        Authorization: `Bearer ${openAiKey}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify(payload),
    });

    if (!resp.ok) {
      return json({ error: "openai_vision_error", status: resp.status }, 502);
    }
    const data = await resp.json();
    const content = data?.choices?.[0]?.message?.content ?? "";
    return json({ content, model: visionModel }, 200);
  }

  // Standard or structured chat completion
  const model = resolveOpenAiModel(task);
  const messages = Array.isArray(body.messages) ? body.messages : [];
  const temperature = Number(body.temperature ?? 0.6);
  const maxTokens = Number(body.max_tokens ?? 2200);
  const jsonMode = Boolean(body.json_mode ?? false);

  if (messages.length === 0) {
    return json({ error: "missing_messages" }, 400);
  }

  const payload: Record<string, unknown> = {
    model,
    messages,
    temperature,
    max_tokens: maxTokens,
  };
  if (jsonMode) {
    payload.response_format = { type: "json_object" };
  }

  const resp = await fetch("https://api.openai.com/v1/chat/completions", {
    method: "POST",
    headers: {
      Authorization: `Bearer ${openAiKey}`,
      "Content-Type": "application/json",
    },
    body: JSON.stringify(payload),
  });

  if (!resp.ok) {
    return json({ error: "openai_chat_error", status: resp.status }, 502);
  }

  const data = await resp.json();
  const content = data?.choices?.[0]?.message?.content ?? "";
  return json({ content, model }, 200);
});

function json(body: Record<string, unknown>, status: number): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      "Content-Type": "application/json",
      "Access-Control-Allow-Origin": "*",
    },
  });
}
