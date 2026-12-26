// Stores goals and workout ticks so every device sees the same data.
// Each device sends a private sync code; data is saved under a hash of that code.
import { getStore } from "@netlify/blobs";

const json = (data, status = 200) =>
    new Response(JSON.stringify(data), { status, headers: { "content-type": "application/json", "cache-control": "no-store" } });

const hash = async (text) => {
    const buf = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(text));
    return [...new Uint8Array(buf)].map((b) => b.toString(16).padStart(2, "0")).join("");
};

// Keep the newest value of each entry.
const merge = (a = {}, b = {}) => {
    const out = { ...a };
    for (const [k, e] of Object.entries(b)) {
        if (!e || typeof e.t !== "number") continue;
        if (!out[k] || e.t > out[k].t) out[k] = { v: e.v ?? null, t: e.t };
    }
    return out;
};

export default async (req) => {
    const code = (req.headers.get("x-sync-code") ?? "").trim().toUpperCase();
    if (!/^[A-Z0-9-]{16,64}$/.test(code)) return json({ error: "missing or invalid sync code" }, 400);

    // Strong consistency so a read right after a save sees it, and merges never use stale data.
    const store = getStore({ name: "routine-sync", consistency: "strong" });
    const id = await hash(code);
    const saved = (await store.get(id, { type: "json" })) ?? { entries: {} };

    if (req.method === "GET") return json(saved);

    if (req.method === "POST") {
        let body;
        try {
            body = await req.json();
        } catch {
            return json({ error: "invalid body" }, 400);
        }
        const entries = merge(saved.entries, body?.entries);
        const next = { entries, updated: Date.now() };
        if (JSON.stringify(next).length > 2_000_000) return json({ error: "too large" }, 413);
        await store.setJSON(id, next);
        return json(next);
    }

    return json({ error: "method not allowed" }, 405);
};

export const config = { path: "/api/sync" };
