# Fashion Store Template (Reusable)

This folder is a starter template for creating separate fashion-store websites for multiple clients.

## Files
- `index.html`: customer-facing store
- `admin.html`: admin login, catalog, categories and order management
- `config.js`: store branding, WhatsApp number and Supabase public config
- `schema.sql`: database schema and basic row-level security policies

## Setup for EACH client
1. Create a separate Supabase project for the client.
2. In Supabase SQL Editor, run all of `schema.sql`.
3. In Supabase Authentication, create the store owner's admin user. Disable public sign-ups if the client does not need customer accounts.
4. Copy the Supabase Project URL and anon/public key into `config.js`. Never put the service_role key in browser code.
5. Change storeName, announcement, hero text/image and WhatsApp number in `config.js`.
6. Deploy this folder as the Root Directory of a new Vercel project connected to the GitHub repository. The folder contains both customer and admin pages.
7. Add products and categories at `/admin.html`.

## Important
- Use a separate Supabase project for every client in this starter version. This keeps each client's products and orders separate.
- Public customers can read active products and submit orders. Admin users can manage catalog and view/update orders.
- This starter records customer order details. It does not verify bKash/Nagad payments automatically, integrate courier APIs, or send digital products automatically.
- Before commercial use, test login, product create/delete, checkout, order access, mobile layout, and all RLS policies in a test project. Add server-side order validation, rate limiting, spam protection and stronger admin role restrictions before handling significant customer volume.
- Client owns their domain and should retain access to their hosting and database accounts.
