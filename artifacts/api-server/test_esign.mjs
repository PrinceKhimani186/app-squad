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
const templateId = process.env.ESIGNATURES_TEMPLATE_ESSENTIALS;

async function test() {
  console.log("Token:", token);
  console.log("Template ID:", templateId);

  const res = await fetch("https://esignatures.com/api/contracts", {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      Authorization: `Basic ${Buffer.from(token + ":").toString("base64")}`,
    },
    body: JSON.stringify({
      template_id: templateId,
      test: "yes",
      signers: [
        {
          name: "Test User",
          email: "test@example.com",
        },
      ],
      placeholder_fields: [
        {
          placeholder_key: "customer_name",
          replace_with_text: "Test User",
        },
        {
          placeholder_key: "package",
          replace_with_text: "Essentials",
        },
        {
          placeholder_key: "price",
          replace_with_text: "$2,997",
        },
        {
          placeholder_key: "date",
          replace_with_text: new Date().toLocaleDateString(),
        },
        {
          placeholder_key: "email",
          replace_with_text: "test@example.com",
        },
      ],
    }),
  });

  console.log("Status:", res.status);
  const data = await res.json();
  console.log("Response Data:", JSON.stringify(data, null, 2));
}

test();
