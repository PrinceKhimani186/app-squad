import { createClient } from '@supabase/supabase-js';
import ws from 'ws';

const url = 'https://bcqwwlrjuencltnrtboa.supabase.co';
const key = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJjcXd3bHJqdWVuY2x0bnJ0Ym9hIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImlhdCI6MTc4MjM1MDg0NSwiZXhwIjoyMDk3OTI2ODQ1fQ.o4CUfN2a-dKu_Nv-NEKTkI6HE4XowMqyQeT3OkIyFnk';
const supabase = createClient(url, key, {
  auth: { persistSession: false, autoRefreshToken: false },
  realtime: {
    transport: ws
  }
});

async function run() {
  console.log('Resetting agreements in database...');
  
  // 1. Delete all user_agreements
  const { error: delErr } = await supabase
    .from('user_agreements')
    .delete()
    .neq('email', 'keep_active_dummy@example.com');
    
  if (delErr) {
    console.error('Delete error:', delErr);
  } else {
    console.log('Cleared user_agreements table.');
  }

  // 2. Set agreement_signed = false in customer_enrollment
  const { error: updErr } = await supabase
    .from('customer_enrollment')
    .update({
      agreement_signed: false,
      document_url: null,
      document_name: null,
      onboarding_status: 'payment_paid'
    })
    .neq('email', 'keep_active_dummy@example.com');

  if (updErr) {
    console.error('Update error:', updErr);
  } else {
    console.log('Reset customer_enrollment agreement status to false for all users.');
  }
}

run();
