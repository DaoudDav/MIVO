// Supabase Edge Function: يطلع توكن LiveKit + بيحط الأفاتار في metadata عشان باقي الناس يشوفوه
import { create, getNumericDate } from "https://deno.land/x/djwt@v3.0.2/mod.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  try {
    const supa = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_ANON_KEY")!,
      { global: { headers: { Authorization: req.headers.get("Authorization")! } } },
    );
    const { data: { user } } = await supa.auth.getUser();
    if (!user) return new Response("Unauthorized", { status: 401, headers: cors });

    const { room } = await req.json();
    const { data: pr } = await supa.from("profiles")
      .select("username, avatar, skin, tee, mic_skin").eq("id", user.id).single();

    const key = await crypto.subtle.importKey(
      "raw", new TextEncoder().encode(Deno.env.get("LIVEKIT_API_SECRET")!),
      { name: "HMAC", hash: "SHA-256" }, false, ["sign"],
    );
    const token = await create({ alg: "HS256", typ: "JWT" }, {
      iss: Deno.env.get("LIVEKIT_API_KEY")!,
      sub: user.id,
      name: pr?.username ?? "user",
      metadata: JSON.stringify({ avatar: pr?.avatar ?? 0, skin: pr?.skin ?? 0, tee: pr?.tee ?? 0 }),
      nbf: getNumericDate(0),
      exp: getNumericDate(60 * 60 * 6),
      video: { room, roomJoin: true, canPublish: true, canSubscribe: true },
    }, key);

    return new Response(JSON.stringify({ token, url: Deno.env.get("LIVEKIT_URL") }),
      { headers: { ...cors, "Content-Type": "application/json" } });
  } catch (e) {
    return new Response(String(e), { status: 500, headers: cors });
  }
});
