// POST = start MoMo prompt, GET ?ref= = check order status
const S = process.env.SUPABASE_URL, K = process.env.SUPABASE_SERVICE_KEY;
const H = { apikey: K, 'Content-Type': 'application/json', ...(K && K.startsWith('eyJ') ? { Authorization: 'Bearer ' + K } : {}) };
const PROV = { mtn: 'mtn', telecel: 'vod', airteltigo: 'atl' };
module.exports = async (req, res) => {
  try {
    if (req.method === 'GET') {
      const r = await fetch(`${S}/rest/v1/orders?reference=eq.${encodeURIComponent(req.query.ref)}&select=status`, { headers: H });
      const [o] = await r.json();
      return res.json({ status: o ? o.status : 'unknown' });
    }
    const { name, phone, network, address } = req.body || {};
    const items = (req.body?.items || []).map(i => ({ id: String(i.id).replace(/[^\w-]/g, ''), flavour: String(i.flavour || '').slice(0, 60), qty: Math.min(50, Math.max(1, i.qty | 0)) }));
    if (!name || !phone || !PROV[network] || !items.length) return res.status(400).json({ error: 'Missing details' });
    // prices and stock come from the database, never from the browser
    const pr = await (await fetch(`${S}/rest/v1/products?id=in.(${items.map(i => i.id).join(',')})&active=eq.true&in_stock=eq.true&select=id,price,sold_out_flavours`, { headers: H })).json();
    const price = Object.fromEntries(pr.map(p => [p.id, Number(p.price)]));
    const gone = Object.fromEntries(pr.map(p => [p.id, p.sold_out_flavours || []]));
    if (items.some(i => !(i.id in price) || gone[i.id].includes(i.flavour))) return res.status(400).json({ error: 'An item or flavour is sold out. Please refresh the page.' });
    const amount = items.reduce((t, i) => t + price[i.id] * i.qty, 0);
    const reference = 'CC' + Date.now();
    await fetch(`${S}/rest/v1/orders`, { method: 'POST', headers: H, body: JSON.stringify({ reference, name, phone, network, address, items, amount }) });
    const p = await (await fetch('https://api.paystack.co/charge', {
      method: 'POST',
      headers: { Authorization: 'Bearer ' + process.env.PAYSTACK_SECRET_KEY, 'Content-Type': 'application/json' },
      body: JSON.stringify({ email: 'orders@catherinecakes.com', amount: Math.round(amount * 100), currency: 'GHS', reference, mobile_money: { phone, provider: PROV[network] } })
    })).json();
    res.json({ reference, amount, message: p.data?.display_text || p.message, status: p.data?.status });
  } catch (e) { res.status(500).json({ error: 'Server error' }); }
};
