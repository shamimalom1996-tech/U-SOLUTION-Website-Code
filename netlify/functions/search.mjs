export default async (request) => {
  const headers = {
    "Content-Type": "application/json; charset=utf-8",
    "Access-Control-Allow-Origin": "*",
    "Access-Control-Allow-Methods": "POST, OPTIONS",
    "Access-Control-Allow-Headers": "Content-Type"
  };
  if (request.method === "OPTIONS") return new Response(null, { status: 204, headers });
  if (request.method !== "POST") return Response.json({ error: "Method not allowed" }, { status: 405, headers });
  try {
    const body = await request.json();
    const query = String(body.query || "").trim().slice(0, 300);
    if (!query) return Response.json({ error: "অনুসন্ধানের বিষয় লিখুন।" }, { status: 400, headers });
    const upstream = await fetch("https://api.tavily.com/search", {
      method: "POST",
      headers: { "Content-Type": "application/json", "X-Tavily-Access-Mode": "keyless" },
      body: JSON.stringify({ query, max_results: 6, search_depth: "basic", include_answer: true })
    });
    const raw = await upstream.text();
    if (!upstream.ok) return Response.json({ error: "বাইরের সার্চ সেবা এই মুহূর্তে সাড়া দিচ্ছে না।", upstream_status: upstream.status }, { status: 502, headers });
    let data;
    try { data = JSON.parse(raw); } catch { return Response.json({ error: "সার্চ সেবার উত্তর পড়া যায়নি।" }, { status: 502, headers }); }
    return Response.json({
      answer: typeof data.answer === "string" ? data.answer : "",
      results: Array.isArray(data.results) ? data.results.slice(0, 6).map(x => ({
        title: String(x.title || ""),
        content: String(x.content || ""),
        url: String(x.url || "")
      })) : []
    }, { headers });
  } catch {
    return Response.json({ error: "সার্চ সংযোগে সমস্যা হয়েছে।" }, { status: 500, headers });
  }
};
