const fs = require("node:fs");

const API_BASE_URL = "https://console-api.akash.network";
const API_KEY = process.env.CONSOLE_API_KEY;
const SDL_PATH = process.argv[2] || "deploy_a100_instaraw.yaml";
const RESULT_PATH = process.argv[3] || "deployment-result-a100-instaraw.json";

const preferredProviders = [
  "akash1ta6d9l4ujhj6ztvveyjuyr3zha3te3txz5nr5d", // US Iowa, A100 80Gi, audited, persistent
  "akash12v6dhc8awlwhv438jjyw80eguhgtm735mfv3fx", // US Iowa, A100 80Gi, audited, persistent
];

if (!API_KEY) {
  console.error("CONSOLE_API_KEY is required.");
  process.exit(1);
}

async function apiRequest(endpoint, options = {}) {
  const response = await fetch(`${API_BASE_URL}${endpoint}`, {
    ...options,
    headers: {
      "Content-Type": "application/json",
      "x-api-key": API_KEY,
      ...(options.headers || {}),
    },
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
    await new Promise((resolve) => setTimeout(resolve, 3000));
  }
  throw new Error("No bids received.");
}

function bidPriceNumber(bid) {
  return Number(bid?.bid?.price?.amount || Number.MAX_SAFE_INTEGER);
}

function gpuLabel(bid) {
  return bid?.bid?.resources_offer?.[0]?.resources?.gpu?.attributes?.map((a) => a.key).join(",") || "";
}

function summarizeBid(bid) {
  const id = bid.bid.id;
  const storage = bid.bid.resources_offer?.[0]?.resources?.storage || [];
  return {
    provider: id.provider,
    price: `${bid.bid.price.amount} ${bid.bid.price.denom}`,
    gpu: gpuLabel(bid),
    storage: storage.map((item) => ({
      name: item.name || "default",
      bytes: item.quantity?.val,
      attributes: item.attributes || [],
    })),
  };
}

function selectBid(bids) {
  const summarized = bids
    .map(summarizeBid)
    .sort((a, b) => Number(a.price.split(" ")[0]) - Number(b.price.split(" ")[0]));
  console.log("received bids:");
  console.log(JSON.stringify(summarized, null, 2));

  for (const provider of preferredProviders) {
    const matching = bids
      .filter((item) => item?.bid?.id?.provider === provider)
      .sort((a, b) => bidPriceNumber(a) - bidPriceNumber(b));
    if (matching.length) return matching[0];
  }

  return bids.slice().sort((a, b) => bidPriceNumber(a) - bidPriceNumber(b))[0];
}

async function main() {
  const sdl = fs.readFileSync(SDL_PATH, "utf8");
  console.log("creating INSTARAW A100 deployment...");
  const created = await apiRequest("/v1/deployments", {
    method: "POST",
    body: JSON.stringify({ data: { sdl, deposit: 5 } }),
  });

  const dseq = created.data.dseq;
  const manifest = created.data.manifest;
  console.log(`created dseq=${dseq}`);

  const bids = await waitForBids(dseq);
  const selected = selectBid(bids);
  const id = selected.bid.id;
  console.log(`selected provider=${id.provider}`);
  console.log(`selected price=${selected.bid.price.amount} ${selected.bid.price.denom}`);
  console.log(`selected gpu=${gpuLabel(selected)}`);

  const lease = await apiRequest("/v1/leases", {
    method: "POST",
    body: JSON.stringify({
      manifest,
      leases: [
        {
          dseq,
          gseq: id.gseq,
          oseq: id.oseq,
          provider: id.provider,
        },
      ],
    }),
  });

  fs.writeFileSync(RESULT_PATH, JSON.stringify({ dseq, selected, lease }, null, 2));
  console.log(`lease created dseq=${dseq}`);
  console.log(`saved ${RESULT_PATH}`);
}

main().catch((error) => {
  console.error(error.message || error);
  process.exit(1);
});
