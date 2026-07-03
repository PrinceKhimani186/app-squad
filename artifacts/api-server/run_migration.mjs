import postgres from "postgres";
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

const dbUrl = process.env.DATABASE_URL;
if (!dbUrl) {
  console.error("Missing DATABASE_URL in process.env");
  process.exit(1);
}

const sql = postgres(dbUrl);

async function run() {
  console.log("Running migration 003_user_agreements.sql...");
  try {
    const migrationSql = fs.readFileSync(
      path.resolve("../../supabase/migrations/003_user_agreements.sql"),
      "utf-8"
    );

    // Split on semicolon to execute statements separately if needed, 
    // but postgres module can execute multi-statement strings directly.
    await sql.unsafe(migrationSql);
    console.log("Migration executed successfully!");
  } catch (err) {
    console.error("Migration failed:", err);
  } finally {
    await sql.end();
  }
}

run();
