import { createClient } from "@supabase/supabase-js";
import dotenv from "dotenv";

dotenv.config({ path: '../../.env' });

const supabaseUrl = process.env.SUPABASE_URL;
const supabaseServiceKey = process.env.SUPABASE_SERVICE_ROLE_KEY;
const supabase = createClient(supabaseUrl, supabaseServiceKey);

async function check() {
  const { data, error } = await supabase
    .from("customer_enrollment")
    .select("*")
    .eq("email", "hetpatel123@gmail.com")
    .maybeSingle();

  console.log("Record for hetpatel123@gmail.com:", data);
  console.log("Error:", error);
}

check();
