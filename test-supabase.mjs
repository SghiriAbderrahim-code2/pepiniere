require('dotenv').config({path:'.env.local'});
const { createClient } = require('@supabase/supabase-js');
console.log('URL:', process.env.NEXT_PUBLIC_SUPABASE_URL);
console.log('Key:', process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY?.substring(0, 20));
const supabase = createClient(process.env.NEXT_PUBLIC_SUPABASE_URL, process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY);
supabase.from('products').select('id').eq('visible', true).limit(1).then(r => {
  console.log('DATA:', r.data?.length, 'ERROR:', r.error?.message);
}).catch(e => console.log('CATCH:', e.message));
