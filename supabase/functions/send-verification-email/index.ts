import "jsr:@supabase/functions-js/edge-runtime.d.ts";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

interface VerificationEmailPayload {
  to: string;
  customerName: string;
  code: string;
}

// Per-email rate limiting: 60s cooldown, max 5 OTPs per 15-minute window
const COOLDOWN_MS = 60_000;
const WINDOW_MS = 15 * 60_000;
const MAX_PER_WINDOW = 5;

const rateLimitStore = new Map<string, { lastSentAt: number; windowStart: number; count: number }>();

function checkRateLimit(email: string): { allowed: boolean; retryAfterSeconds?: number; reason?: string } {
  const now = Date.now();
  const key = email.trim().toLowerCase();
  const entry = rateLimitStore.get(key);

  if (!entry) {
    rateLimitStore.set(key, { lastSentAt: now, windowStart: now, count: 1 });
    return { allowed: true };
  }

  const sinceLast = now - entry.lastSentAt;
  if (sinceLast < COOLDOWN_MS) {
    const retryAfterSeconds = Math.ceil((COOLDOWN_MS - sinceLast) / 1000);
    return {
      allowed: false,
      retryAfterSeconds,
      reason: `Please wait ${retryAfterSeconds}s before requesting another OTP.`,
    };
  }

  if (now - entry.windowStart > WINDOW_MS) {
    rateLimitStore.set(key, { lastSentAt: now, windowStart: now, count: 1 });
    return { allowed: true };
  }

  if (entry.count >= MAX_PER_WINDOW) {
    const retryAfterSeconds = Math.ceil((WINDOW_MS - (now - entry.windowStart)) / 1000);
    return {
      allowed: false,
      retryAfterSeconds,
      reason: `OTP limit reached (5 per 15 min). Try again in ${Math.ceil(retryAfterSeconds / 60)}m.`,
    };
  }

  entry.lastSentAt = now;
  entry.count += 1;
  rateLimitStore.set(key, entry);
  return { allowed: true };
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const resendApiKey = Deno.env.get("RESEND_API_KEY");
    if (!resendApiKey) {
      return new Response(
        JSON.stringify({ error: "RESEND_API_KEY secret is not configured in Supabase." }),
        { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    const body = (await req.json()) as VerificationEmailPayload;
    if (!body.to || !body.code) {
      return new Response(
        JSON.stringify({ error: "Missing required fields: to, code" }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    const limit = checkRateLimit(body.to);
    if (!limit.allowed) {
      return new Response(
        JSON.stringify({ error: limit.reason, retryAfterSeconds: limit.retryAfterSeconds }),
        {
          status: 429,
          headers: {
            ...corsHeaders,
            "Content-Type": "application/json",
            "Retry-After": String(limit.retryAfterSeconds ?? 60),
          },
        },
      );
    }

    const html = `
      <div style="background:#FBF9F6;padding:32px 20px;font-family:-apple-system,BlinkMacSystemFont,'Segoe UI',Roboto,sans-serif;color:#1B1C1A;">
        <div style="max-width:520px;margin:0 auto;background:#FFFFFF;border:1.5px solid #1B1C1A;border-radius:4px;padding:28px;">
          <div style="display:flex;justify-content:space-between;align-items:center;border-bottom:1.5px solid #C0C8C3;padding-bottom:16px;margin-bottom:24px;">
            <span style="font-size:20px;font-weight:700;color:#002B1E;">NShop Horology</span>
            <span style="font-family:monospace;font-size:12px;font-weight:600;color:#002B1E;background:#BBEDD6;padding:4px 10px;border-radius:999px;">OTP VERIFICATION</span>
          </div>
          <h1 style="font-size:24px;margin:0 0 8px 0;color:#1B1C1A;">Verify your email, ${body.customerName || "Member"}.</h1>
          <p style="font-size:14px;line-height:1.5;color:#414944;margin:0 0 24px 0;">
            Enter the 6-digit OTP code below to continue with your NShop Horology account.
          </p>
          <div style="background:#002B1E;border-radius:4px;padding:20px;text-align:center;margin-bottom:20px;">
            <div style="font-family:monospace;font-size:32px;font-weight:700;letter-spacing:8px;color:#FBF9F6;">${body.code}</div>
          </div>
          <p style="font-size:12px;color:#414944;line-height:1.5;margin:0;">
            If you did not request this OTP, you can safely ignore this email.
          </p>
        </div>
      </div>
    `;

    const res = await fetch("https://api.resend.com/emails", {
      method: "POST",
      headers: {
        Authorization: `Bearer ${resendApiKey}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({
        from: "NShop Horology <nshop-hi@aurosphere.automindiq.tech>",
        to: [body.to],
        subject: `${body.code} is your NShop Horology OTP code`,
        html,
      }),
    });

    const data = await res.json();
    if (!res.ok) {
      return new Response(JSON.stringify({ error: data }), {
        status: res.status,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    return new Response(JSON.stringify({ success: true, id: data.id }), {
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  } catch (err) {
    return new Response(JSON.stringify({ error: String(err) }), {
      status: 500,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }
});
