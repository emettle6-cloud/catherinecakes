# CatherineCakes – setup (no coding needed)
1. **GitHub**: create a repo, upload everything in this folder (drag & drop works).
2. **Supabase**: new project > SQL Editor > paste `supabase/schema.sql` > Run. Copy Project URL and the *service_role* key (Settings > API).
3. **Paystack** (supports MTN, Telecel, AirtelTigo prompts in Ghana): create account, get the secret key. Settings > API > Webhook URL: `https://catherinecakes.com/api/webhook`
4. **Vercel**: Add New Project > import the GitHub repo > Environment Variables: the 3 values in `.env.example` > Deploy.
5. **Domain**: Vercel > Settings > Domains > add your domain, then change the DNS records at Squarespace to the ones Vercel shows.
Notes: change prices only in Supabase table `products` (also in `index.html` list for display). Telecel/AirtelTigo may ask for a voucher/OTP; test each network with GH₵1 before launch.

## Admin panel (add/remove items, prices, stock, offers)
1. Supabase > SQL Editor > paste `supabase/update.sql` > Run.
2. Supabase > Authentication > Users > **Add user** (your email + a strong password, tick auto-confirm). Then Authentication > Sign In / Providers: turn **off** "Allow new users to sign up".
3. SQL Editor: `insert into admins values ('your-email-here');` > Run.
4. Open `config.js`, put in your Project URL and the **publishable** key (Settings > API Keys; older projects: the anon key). Never put the secret/service_role key here.
5. Upload to GitHub keeping the folders. Admin page: `yourdomain.com/admin.html`.
6. Category pictures: unzip the 6 pictures into `assets/cat/`, or change them any time in Admin > Category pictures.

## Update 2 (product tiles, flavours, contact numbers, hero)
Run `supabase/update2.sql` in the Supabase SQL Editor, then upload all files. In Admin you can now set flavours per product (and mark single flavours sold out), change phone/WhatsApp/email under "Contact numbers", and change the hero picture or video under "Hero".
