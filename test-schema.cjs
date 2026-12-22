const { readFileSync } = require('fs');
const { join } = require('path');
const dotenv = require('dotenv');

const env = dotenv.parse(readFileSync(join(__dirname, '.env.local')));
const supabase = require('@supabase/supabase-js').createClient(env.NEXT_PUBLIC_SUPABASE_URL, env.SUPABASE_SERVICE_ROLE_KEY);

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
