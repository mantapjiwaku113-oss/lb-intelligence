// LB INTELLIGENCE · Free public-source researcher for AI Shorts Studio
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};
function json(status: number, body: unknown) {
  return new Response(JSON.stringify(body), { status, headers: { ...corsHeaders, "Content-Type": "application/json" } });
}
function clean(value: string, max = 1200) {
  return value.replace(/<[^>]*>/g, " ").replace(/&amp;/g, "&").replace(/&quot;/g, '"')
    .replace(/&#39;/g, "'").replace(/&lt;/g, "<").replace(/&gt;/g, ">")
    .replace(/\s+/g, " ").trim().slice(0, max);
}
Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return json(405, { error: "Method tidak diizinkan." });
  try {
    const token = (req.headers.get("Authorization") ?? "").replace(/^Bearer\s+/i, "").trim();
    if (!token) return json(401, { error: "Sesi OWNER tidak ditemukan." });
    const url = Deno.env.get("SUPABASE_URL");
    const key = Deno.env.get("SUPABASE_ANON_KEY") ?? Deno.env.get("SUPABASE_PUBLISHABLE_KEY");
    if (!url || !key) return json(500, { error: "Konfigurasi Supabase belum lengkap." });
    const db = createClient(url, key, { global: { headers: { Authorization: `Bearer ${token}` } }, auth: { persistSession: false, autoRefreshToken: false } });
    const { data: auth, error: authError } = await db.auth.getUser(token);
    if (authError || !auth.user) return json(401, { error: "Sesi login tidak valid." });
    const { data: profile, error: profileError } = await db.from("profiles").select("role").eq("id", auth.user.id).maybeSingle();
    if (profileError || String(profile?.role ?? "").toLowerCase() !== "owner") return json(403, { error: "Fitur ini hanya untuk OWNER." });
    const body = await req.json();
    const projectId = String(body?.project_id ?? "");
    if (!projectId) return json(400, { error: "project_id wajib diisi." });
    const { data: project, error: projectError } = await db.from("shorts_projects")
      .select("id,title,topic,status,workflow").eq("id", projectId).eq("owner_id", auth.user.id).maybeSingle();
    if (projectError || !project) return json(404, { error: "Proyek tidak ditemukan atau bukan milik OWNER." });
    if (["script","production","quality_check","owner_review","approved","published"].includes(project.status)) {
      return json(409, { error: "Riset proyek ini sudah selesai atau sudah melewati tahap riset." });
    }
    const query = `${project.title} ${project.topic} fenomena alam 2026`.trim().slice(0, 240);
    const rssUrl = "https://news.google.com/rss/search?q=" + encodeURIComponent(query) + "&hl=id&gl=ID&ceid=ID:id";
    const response = await fetch(rssUrl, { headers: { "User-Agent": "LB-Intelligence-Researcher/1.0" }, signal: AbortSignal.timeout(20000) });
    if (!response.ok) return json(502, { error: `Sumber berita publik mengembalikan HTTP ${response.status}.` });
    const xml = await response.text();
    const doc = new DOMParser().parseFromString(xml, "text/xml");
    const items = Array.from(doc.querySelectorAll("item")).slice(0, 8).map((item) => ({
      title: clean(item.querySelector("title")?.textContent ?? "", 240),
      link: (item.querySelector("link")?.textContent ?? "").trim(),
      published: clean(item.querySelector("pubDate")?.textContent ?? "", 100),
      summary: clean(item.querySelector("description")?.textContent ?? "", 700),
    })).filter((item) => item.title && /^https?:\/\//i.test(item.link));
    if (!items.length) return json(502, { error: "Belum ditemukan sumber berita yang cocok. Coba perjelas topik proyek." });
    const workflow = Array.isArray(project.workflow) ? project.workflow : [];
    const nextWorkflow = workflow.map((step: any) => {
      if (step.stage === "research") return { ...step, status: "completed", completed_at: new Date().toISOString() };
      if (step.stage === "script") return { ...step, status: "queued" };
      return step;
    });
    const { error: saveError } = await db.from("shorts_projects").update({
      research: items, status: "script", workflow: nextWorkflow, updated_at: new Date().toISOString(),
    }).eq("id", project.id).eq("owner_id", auth.user.id);
    if (saveError) return json(500, { error: "Gagal menyimpan hasil riset: " + saveError.message });
    return json(200, { success: true, count: items.length, query, research: items, next_stage: "script" });
  } catch (error) {
    console.error("shorts-researcher error:", error);
    return json(500, { error: error instanceof Error ? error.message : "Kesalahan internal." });
  }
});
