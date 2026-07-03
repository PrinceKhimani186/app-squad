import fs from "fs";
import path from "path";

// Read .env file manually
const envPath = path.resolve("../../.env");
if (fs.existsSync(envPath)) {
  const content = fs.readFileSync(envPath, "utf-8");
  content.split("\n").forEach(line => {
    const trimmed = line.trim();
    if (trimmed && !trimmed.startsWith("#")) {
      const parts = trimmed.split("=");
      if (parts.length >= 2) {
        const key = parts[0].trim();
        const value = parts.slice(1).join("=").trim();
        process.env[key] = value;
      }
    }
  });
}

const token = process.env.ESIGNATURES_TOKEN;
const contractId = "5b9afb43-5b16-4185-bde4-1a7d0dc771ad"; // Prince's contract ID

async function test() {
  console.log("Token:", token);
  console.log("Contract ID:", contractId);

  const res = await fetch(`https://esignatures.com/api/contracts/${contractId}`, {
    method: "GET",
    headers: {
      Authorization: `Basic ${Buffer.from(token + ":").toString("base64")}`,
    },
  });

  console.log("Status:", res.status);
  const data = await res.json();
  console.log("Response Data:", JSON.stringify(data, null, 2));
}

test();
