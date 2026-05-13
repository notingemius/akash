const fs = require("node:fs");

const API_BASE_URL = "https://console-api.akash.network";
const API_KEY = process.env.CONSOLE_API_KEY;
const SDL_PATH = process.argv[2] || "deploy.yaml";

const preferredProviders = [
  "akash1hgulk6aekakqzc0v6wukrd3dy9n90f5gkl4ezk", // PT, rtx3090ti 24Gi, persistent
  "akash1gxxnjzd4q3c2wgsu2kkz626t7reqcf672chn3c", // DE, rtx3090 24Gi, persistent
  "akash18ga02jzaq8cw52anyhzkwta5wygufgu6zsz6xc", // HR, rtx3090 24Gi, persistent
  "akash16yr3wxt97ae045a06kr3ycde9srcgpg8syjxxm", // BE, rtx6000 24Gi, persistent
  "akash17whuchjwdlm3l8z3pdzaw8sqyeelmxua54qejw", // DE, rtx4090 24Gi
  "akash1t5k2a687erc2mqwtnf6w9um3hr96gkc2f64v3p", // GB, rtx5090 32Gi
  "akash15uc29tz7l7umw77rh7l5mh90jzq4h8kqc36vu0", // CH, pro6000 96Gi
  "akash15pkdkewzarpsx42t98vzf45h42hlq6ra8w96hr", // NL/GB, h100 80Gi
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

async function waitForBids(dseq, attempts = 30) {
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

function selectBid(bids) {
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
  console.log("creating deployment...");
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

  fs.writeFileSync("deployment-result.json", JSON.stringify({ dseq, selected, lease }, null, 2));
  console.log(`lease created dseq=${dseq}`);
}

main().catch((error) => {
  console.error(error.message || error);
  process.exit(1);
});
