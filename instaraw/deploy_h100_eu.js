const fs = require("node:fs");

const API_BASE_URL = "https://console-api.akash.network";
const API_KEY = process.env.CONSOLE_API_KEY;
const SDL_PATH = process.argv[2] || "deploy_h100_eu.yaml";

const preferredProviders = [
  "akash15pkdkewzarpsx42t98vzf45h42hlq6ra8w96hr", // Europe/UK, h100 80Gi, persistent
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

async function waitForBids(dseq, attempts = 40) {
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
  return {
    provider: id.provider,
    price: `${bid.bid.price.amount} ${bid.bid.price.denom}`,
    gpu: gpuLabel(bid),
  };
}

function selectBid(bids) {
  const acceptable = bids
    .filter((item) => preferredProviders.includes(item?.bid?.id?.provider))
    .sort((a, b) => bidPriceNumber(a) - bidPriceNumber(b));
  if (!acceptable.length) {
    console.log("received bids:");
    console.log(JSON.stringify(bids.map(summarizeBid), null, 2));
    throw new Error("No preferred Europe H100 provider bid received; not creating lease.");
  }
  return acceptable[0];
}

async function main() {
  const sdl = fs.readFileSync(SDL_PATH, "utf8");
  console.log("creating H100 EU deployment...");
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

  fs.writeFileSync("deployment-result-h100-eu.json", JSON.stringify({ dseq, selected, lease }, null, 2));
  console.log(`lease created dseq=${dseq}`);
}

main().catch((error) => {
  console.error(error.message || error);
  process.exit(1);
});
