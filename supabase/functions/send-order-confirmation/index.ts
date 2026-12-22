import "jsr:@supabase/functions-js/edge-runtime.d.ts";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

interface OrderEmailPayload {
  to: string;
  customerName: string;
  customerPhone?: string;
  orderNumber: string;
  productName: string;
  variantLabel: string;
  imageUrl?: string;
  total: number;
  subtotal?: number;
  discount?: number;
  couponCode?: string;
  shippingFee?: number;
  etaLabel: string;
  shippingAddress: string;
  paymentMethod?: string;
  transactionId?: string;
  status?: string;
}

function formatInr(amount: number): string {
  return `₹${Math.round(amount).toLocaleString("en-IN")}`;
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

    const body = (await req.json()) as OrderEmailPayload;
    if (!body.to || !body.orderNumber) {
      return new Response(
        JSON.stringify({ error: "Missing required fields: to, orderNumber" }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    const statusUpper = (body.status ?? "CONFIRMED").toUpperCase();
    const isDelivered = statusUpper === "DELIVERED";
    const isCancelled = statusUpper === "CANCELLED";
    const formattedTotal = formatInr(Number(body.total ?? 0));
    const paymentMethod = body.paymentMethod || "Razorpay";
    const transactionId = body.transactionId || body.orderNumber;
    const imageUrl = body.imageUrl || "";

    const badgeText = isCancelled
      ? `CANCELLED · ${body.orderNumber}`
      : isDelivered
        ? `DELIVERED · ${body.orderNumber}`
        : `CONFIRMED · ${body.orderNumber}`;
    const badgeColor = isCancelled ? "#93000A" : isDelivered ? "#002B1E" : "#A73918";
    const badgeBg = isCancelled ? "#FFDAD6" : isDelivered ? "#BBEDD6" : "#FFDBD1";

    const heading = isCancelled
      ? `Order cancelled, ${body.customerName || "Member"}.`
      : isDelivered
        ? `Delivered, ${body.customerName || "Member"}.`
        : `Order placed successfully, ${body.customerName || "Member"}.`;
    const intro = isCancelled
      ? "Your NShop Horology order has been cancelled. Any eligible Razorpay refund will be processed to your original payment method within 3–5 business days."
      : isDelivered
        ? "Your NShop Horology Edition 01 timepiece has been delivered. Thank you for collecting with us."
        : "Your Edition 01 timepiece order is confirmed and being prepared at our NShop Horology atelier.";

    const subject = isCancelled
      ? `NShop Horology Order ${body.orderNumber} Cancelled`
      : isDelivered
        ? `NShop Horology Order ${body.orderNumber} Delivered`
        : `NShop Horology Order ${body.orderNumber} Confirmed`;

    const discountRow = body.discount && body.discount > 0
      ? `<div style="display:flex;justify-content:space-between;margin-bottom:6px;">
           <span style="font-size:13px;color:#002B1E;">Coupon (${body.couponCode || "DISCOUNT"})</span>
           <strong style="font-family:monospace;font-size:13px;color:#002B1E;">-${formatInr(body.discount)}</strong>
         </div>`
      : "";

    const productImgHtml = imageUrl
      ? `<img src="${imageUrl}" alt="${body.productName}" width="84" height="84" style="width:84px;height:84px;object-fit:contain;background:#FFFFFF;border:1px solid #C0C8C3;border-radius:4px;padding:6px;margin-right:14px;" />`
      : "";

    const html = `
      <div style="background:#FBF9F6;padding:32px 20px;font-family:-apple-system,BlinkMacSystemFont,'Segoe UI',Roboto,sans-serif;color:#1B1C1A;">
        <div style="max-width:540px;margin:0 auto;background:#FFFFFF;border:1.5px solid #1B1C1A;border-radius:4px;padding:28px;">
          <div style="display:flex;justify-content:space-between;align-items:center;border-bottom:1.5px solid #C0C8C3;padding-bottom:16px;margin-bottom:24px;">
            <span style="font-size:20px;font-weight:700;color:#002B1E;">NShop Horology</span>
            <span style="font-family:monospace;font-size:12px;font-weight:600;color:${badgeColor};background:${badgeBg};padding:4px 10px;border-radius:999px;">${badgeText}</span>
          </div>
          <h1 style="font-size:24px;margin:0 0 8px 0;color:#1B1C1A;">${heading}</h1>
          <p style="font-size:14px;line-height:1.5;color:#414944;margin:0 0 24px 0;">
            ${intro}
          </p>
          <div style="background:#F5F3F0;border:1.5px solid #C0C8C3;border-radius:4px;padding:16px;margin-bottom:20px;">
            <div style="font-size:12px;font-family:monospace;color:#414944;margin-bottom:10px;">PRODUCT & PAYMENT DETAILS</div>
            <div style="display:flex;align-items:center;margin-bottom:14px;">
              ${productImgHtml}
              <div>
                <div style="font-size:16px;font-weight:600;color:#1B1C1A;">${body.productName}</div>
                <div style="font-size:13px;color:#414944;margin-top:2px;">${body.variantLabel}</div>
                <div style="font-size:12px;font-family:monospace;color:#002B1E;margin-top:4px;">Order ${body.orderNumber}</div>
              </div>
            </div>
            <div style="border-top:1px solid #C0C8C3;padding-top:10px;">
              <div style="display:flex;justify-content:space-between;margin-bottom:6px;">
                <span style="font-size:13px;color:#414944;">Payment method</span>
                <strong style="font-family:monospace;font-size:13px;color:#1B1C1A;">${paymentMethod}</strong>
              </div>
              <div style="display:flex;justify-content:space-between;margin-bottom:6px;">
                <span style="font-size:13px;color:#414944;">Transaction ID</span>
                <strong style="font-family:monospace;font-size:13px;color:#1B1C1A;">${transactionId}</strong>
              </div>
              ${discountRow}
              <div style="display:flex;justify-content:space-between;border-top:1px dashed #C0C8C3;padding-top:8px;margin-top:6px;">
                <span style="font-size:14px;color:#414944;">${isCancelled ? "Order amount" : "Total paid"}</span>
                <strong style="font-family:monospace;font-size:16px;color:#002B1E;">${formattedTotal}</strong>
              </div>
            </div>
          </div>
          <div style="font-size:13px;color:#414944;line-height:1.6;">
            <div><strong>Customer:</strong> ${body.customerName || "Member"} (${body.to})${body.customerPhone ? ` · ${body.customerPhone}` : ""}</div>
            <div><strong>Order status:</strong> ${statusUpper}</div>
            <div><strong>Delivery:</strong> ${isCancelled ? "Cancelled" : isDelivered ? "Delivered" : body.etaLabel}</div>
            <div><strong>Shipping address:</strong> ${body.shippingAddress || "Not provided"}</div>
          </div>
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
        subject,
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
