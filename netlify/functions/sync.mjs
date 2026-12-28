// Stores goals and workout ticks so every device sees the same data.
// One shared record for the whole site; every device syncs to it automatically.
import { getStore } from "@netlify/blobs";

const json = (data, status = 200) =>
    new Response(JSON.stringify(data), { status, headers: { "content-type": "application/json", "cache-control": "no-store" } });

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
    // Strong consistency so a read right after a save sees it, and merges never use stale data.
    const store = getStore({ name: "routine-sync", consistency: "strong" });
    const id = "routine";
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
