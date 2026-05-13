const fs = require("node:fs");
const path = require("node:path");

const API_BASE_URL = "https://console-api.akash.network";
const API_KEY = process.env.CONSOLE_API_KEY;
const SDL_PATH = process.argv[2] || path.join(__dirname, "deploy_h100_full.yaml");
const DEPOSIT = Number(process.env.DEPOSIT || 5);

// Allowlist of providers known to have h100/80Gi capacity (current Akash inventory)
const preferredProviders = [
  "akash17erkmem6xcugfnew2c0ujfqtet32j29ztk03jt", // US Washington H100 80Gi (provider.h100.wdc.hh)
  "akash15pkdkewzarpsx42t98vzf45h42hlq6ra8w96hr", // UK England H100 80Gi (provider.h100.ams)
];

if (!API_KEY) {
  console.error("CONSOLE_API_KEY (or `akashi` secret) is required.");
  process.exit(1);
}

async function apiRequest(endpoint, options = {}) {
  const response = await fetch(`${API_BASE_URL}${endpoint}`, {
    ...options,
    headers: {
      "Content-Type": "application/json",
      "x-api-key": API_KEY,
      ...(options.headers || {})
    }
  });
  const text = await response.text();
  let data;
  try {
    data = text ? JSON.parse(text) : {};
  } catch {
    data = text;
  }
  if (!response.ok) {
    throw new Error(`API ${response.status}: ${typeof data === "string" ? data : JSON.stringify(data)}`);
  }
  return data;
}

async function waitForBids(dseq, attempts = 60) {
  for (let i = 1; i <= attempts; i++) {
    const response = await apiRequest(`/v1/bids?dseq=${encodeURIComponent(dseq)}`);
    const bids = response.data || [];
    console.log(`bids ${i}/${attempts}: ${bids.length}`);
    if (bids.length) return bids;
    await new Promise(r => setTimeout(r, 3000));
  }
  throw new Error("No bids received.");
}

const bidPrice = b => Number(b?.bid?.price?.amount || Number.MAX_SAFE_INTEGER);
const gpuAttr = b => b?.bid?.resources_offer?.[0]?.resources?.gpu?.attributes?.map(a => a.key).join(",") || "";

function selectBid(bids) {
  const summary = bids.map(b => ({
    provider: b.bid.id.provider,
    price: `${b.bid.price.amount} ${b.bid.price.denom}`,
    gpu: gpuAttr(b)
  })).sort((a, b) => Number(a.price.split(" ")[0]) - Number(b.price.split(" ")[0]));
  console.log("received bids:");
  console.log(JSON.stringify(summary, null, 2));

  for (const provider of preferredProviders) {
    const matching = bids
      .filter(b => b?.bid?.id?.provider === provider)
      .sort((a, b) => bidPrice(a) - bidPrice(b));
    if (matching.length) return matching[0];
  }
  return [...bids].sort((a, b) => bidPrice(a) - bidPrice(b))[0];
}

async function main() {
  const sdl = fs.readFileSync(SDL_PATH, "utf8");
  console.log(`creating deployment from ${SDL_PATH} (deposit=${DEPOSIT} AKT)...`);
  const created = await apiRequest("/v1/deployments", {
    method: "POST",
    body: JSON.stringify({ data: { sdl, deposit: DEPOSIT } })
  });

  const dseq = created.data.dseq;
  const manifest = created.data.manifest;
  console.log(`created dseq=${dseq}`);

  const bids = await waitForBids(dseq);
  const selected = selectBid(bids);
  const id = selected.bid.id;
  console.log(`selected provider=${id.provider} price=${selected.bid.price.amount} ${selected.bid.price.denom} gpu=${gpuAttr(selected)}`);

  const lease = await apiRequest("/v1/leases", {
    method: "POST",
    body: JSON.stringify({
      manifest,
      leases: [{ dseq, gseq: id.gseq, oseq: id.oseq, provider: id.provider }]
    })
  });

  const outPath = path.join(__dirname, "deployment-result-h100-full.json");
  fs.writeFileSync(outPath, JSON.stringify({ dseq, selected, lease }, null, 2));
  console.log(`lease created dseq=${dseq} → ${outPath}`);
  console.log("now poll /v1/leases for hostUri or use deploy_h100_full_status.js");
}

main().catch(e => {
  console.error(e.message || e);
  process.exit(1);
});
