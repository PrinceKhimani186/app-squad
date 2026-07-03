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
  console.log("Marking agreement as signed for:", email);

  const { data, error } = await supabase
    .from("customer_enrollment")
    .update({
      agreement_signed: true,
      onboarding_status: "agreement_signed"
    })
    .eq("email", email)
    .select();

  if (error) {
    console.error("Update failed:", error.message);
  } else {
    console.log("Update succeeded! Record marked signed:", JSON.stringify(data, null, 2));
  }
}

run();
