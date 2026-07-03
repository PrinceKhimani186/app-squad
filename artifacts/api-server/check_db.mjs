import { createClient } from '@supabase/supabase-js';

const url = 'https://bcqwwlrjuencltnrtboa.supabase.co';
const key = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJjcXd3bHJqdWVuY2x0bnJ0Ym9hIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImlhdCI6MTc4MjM1MDg0NSwiZXhwIjoyMDk3OTI2ODQ1fQ.o4CUfN2a-dKu_Nv-NEKTkI6HE4XowMqyQeT3OkIyFnk';
const supabase = createClient(url, key);

async function run() {
  console.log("Searching customer_enrollment...");
  const { data: d1 } = await supabase.from('customer_enrollment').select('*').eq('email', 'het123@gmail.com');
  console.log("customer_enrollment match:", d1);

  console.log("Searching app_users...");
  const { data: d2 } = await supabase.from('app_users').select('*').eq('email', 'het123@gmail.com');
  console.log("app_users match:", d2);
}

run();
