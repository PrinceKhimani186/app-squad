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

async function createContract(email, firstName, lastName, selectedPlan) {
  const token = process.env.ESIGNATURES_TOKEN;
  const templateId = process.env.ESIGNATURES_TEMPLATE_ESSENTIALS; // default test template

  if (!token || !templateId) {
    console.error("Missing ESIGNATURES_TOKEN or template ID in env");
    return null;
  }

  const fullName = `${firstName} ${lastName}`.trim();
  
  try {
    const res = await fetch("https://esignatures.com/api/contracts", {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        Authorization: `Basic ${Buffer.from(token + ":").toString("base64")}`,
      },
      body: JSON.stringify({
        template_id: templateId,
        test: "yes", // Sandbox mode
        signers: [
          {
            name: fullName,
            email: email,
          },
        ],
        placeholder_fields: [
          {
            placeholder_key: "customer_name",
            replace_with_text: fullName,
          },
          {
            placeholder_key: "package",
            replace_with_text: "Ownership Accelerator",
          },
          {
            placeholder_key: "price",
            replace_with_text: "$4,997",
          },
          {
            placeholder_key: "date",
            replace_with_text: new Date().toLocaleDateString(),
          },
          {
            placeholder_key: "email",
            replace_with_text: email,
          },
        ],
      }),
    });

    if (!res.ok) {
      const errText = await res.text();
      console.error("eSignatures API call failed:", res.status, errText);
      return null;
    }

    const data = await res.json();
    return {
      contractId: data.data?.contract?.id,
      signPageUrl: data.data?.contract?.signers?.[0]?.sign_page_url,
    };
  } catch (err) {
    console.error("Error calling eSignatures:", err);
    return null;
  }
}

async function run() {
  const email = "princekhimani186@gmail.com";
  console.log("Generating real contract and database record for:", email);

  // 1 — Generate the real contract from eSignatures.io
  const contract = await createContract(email, "Prince", "Khimani", "accelerator");
  if (!contract) {
    console.error("Failed to generate contract.");
    return;
  }

  console.log("Generated Contract:", contract);

  // 2 — Upsert into Supabase
  const { data, error } = await supabase
    .from("customer_enrollment")
    .upsert({
      email: email,
      full_name: "Prince Khimani",
      agreement_signing_url: contract.signPageUrl,
      agreement_contract_id: contract.contractId,
      agreement_signed: false,
      onboarding_status: "payment_completed",
      payment_status: "paid"
    }, { onConflict: "email" })
    .select();

  if (error) {
    console.error("Supabase upsert failed:", error.message);
  } else {
    console.log("Supabase record upserted successfully!");
  }
}

run();
