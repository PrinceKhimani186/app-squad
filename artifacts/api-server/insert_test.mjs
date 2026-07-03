global.WebSocket = class {};

import { createClient } from "@supabase/supabase-js";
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

const url = process.env.SUPABASE_URL;
const key = process.env.SUPABASE_SERVICE_ROLE_KEY || process.env.SUPABASE_ANON_KEY;

if (!url || !key) {
  console.error("Missing Supabase credentials in process.env");
  process.exit(1);
}

const supabase = createClient(url, key);

async function run() {
  const email = "het@gmail.com";
  console.log("Upserting test enrollment record for:", email);

  // Define a nice mock agreement signing url (e.g. a sample embedded contract)
  const mockSigningUrl = "https://wikipedia.org";

  const { data, error } = await supabase
    .from("customer_enrollment")
    .upsert({
      email: email,
      full_name: "Prince Khimani",
      agreement_signing_url: mockSigningUrl,
      agreement_contract_id: "test_contract_123",
      agreement_signed: false,
      onboarding_status: "payment_completed",
      payment_status: "paid"
    }, { onConflict: "email" })
    .select();

  if (error) {
    console.error("Upsert failed:", error.message);
  } else {
    console.log("Upsert succeeded! Record created/updated:", JSON.stringify(data, null, 2));
  }
}

run();
