import 'dotenv/config';
import { createClient } from '@supabase/supabase-js';

const supabase = createClient(process.env.NEXT_PUBLIC_SUPABASE_URL, process.env.SUPABASE_SERVICE_ROLE_KEY);
const userId = '900774f6-db24-4097-8e11-28c75481848a';

async function main() {
  const { data: products, error: pErr } = await supabase.from('products').select('*').limit(1);
  console.log('Products:', pErr?.message || 'exists');

  const { data: { user } } = await supabase.auth.getUser();
  console.log('Current user:', user?.id, user?.email);

  const { data: users } = await supabase.auth.admin.listUsers();
  console.log('Total users:', users?.users?.length);
  users?.users?.forEach(u => console.log('  -', u.email, u.id));
}

main().catch(e => console.log('Error:', e.message));
