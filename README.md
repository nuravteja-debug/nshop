# NShop Horology

**Live Website:** [https://nshop.nuravteja.workers.dev/](https://nshop.nuravteja.workers.dev/)

**NShop Horology** is a multi-platform Flutter e-commerce application and responsive website for a curated **10-watch Edition 01 collection**, built with a Warm Editorial Minimalism + Brutalist-Lite design system (`#FBF9F6` cream surface, `#002B1E` deep forest emerald, `#A73918` burnt terracotta, 4px corners, 1.5px ink borders, and Playfair / Poppins / Red Hat Mono typography).

---

## Features

- **10-Watch Horology Catalog**:
  - `Chrono 38`, `Meridian 40`, `Apex Field 36`, `Solstice 37`, `Atelier Chrono`, `Valencia Auto`, `Scout 38`, `Monolith 36`, `Nordic 41`, and `Horizon 40` across `Chronograph`, `Automatic`, `Field`, and `Dress` categories.
- **Scroll-Animated Watch Showcase & Pro UI**:
  - Home-first storefront with animated `NSHOP HOROLOGY` brand header, split editorial hero on desktop, hover-lift & zoom product cards, `Hero` transitions, and a full-page vertical scroll-linked **3D Showcase**.
  - Responsive 2-column Product Detail, Bag, Checkout, Wishlist, Search, Orders, Notifications, and Settings pages.
- **Authentication & Member Profile (Supabase)**:
  - Email/Password sign-in & account creation, password reset, and **Continue with Google** OAuth.
  - Post-login profile completion (`Full name`, `Phone number`, `Delivery address`, `City / State`) synced to Supabase `public.profiles`.
- **Database & Order Confirmation Emails (Supabase + Resend)**:
  - PostgreSQL schema (`supabase/schema.sql`) with Row Level Security (RLS) for `profiles`, `products`, `wishlists`, `bag_items`, `orders`, and `notifications`.
  - Supabase Edge Function (`send-order-confirmation`) powered by **Resend** to send HTML order confirmation emails upon checkout.

---

## Project Structure

```text
lib/
  main.dart                       # App entrypoint, Supabase init, OAuth redirect routing
  models/nshop_models.dart        # Watch, BagItem, OrderRecord, AppNotification models
  services/supabase_service.dart  # Supabase Auth, Postgres sync, & Edge Function email client
  state/nshop_state.dart          # ChangeNotifier state & 10-watch catalog
  theme/nshop_theme.dart          # NShop color, spacing, motion, & typography tokens
  widgets/nshop_widgets.dart      # Animated brand header, Hero, heart pop, Google logo, top bar
  screens/
    main_shell.dart               # Responsive web top bar & mobile bottom navigation shell
    home_screen.dart              # Storefront with split hero, category filters, & watch grid
    onboarding_screen.dart        # Full-page scroll-animated watch showcase
    login_screen.dart             # Email/password & Google OAuth login
    profile_setup_screen.dart     # Post-login name, phone, address, & city form
    product_detail_screen.dart    # 2-column watch detail, colorways, case sizes, & size guide
    search_screen.dart            # Live search, trending chips, & price ceiling filters
    bag_screen.dart               # Quantity steppers, promo codes (DROP10 / WELCOME15), summary
    checkout_screen.dart          # Delivery speed, payment tabs, & Resend email confirmation
    wishlist_screen.dart          # Saved watches & move-to-bag
    orders_screen.dart            # Order history & 4-step shipment timeline
    notifications_screen.dart     # Alerts & read state
    settings_screen.dart          # Member profile, switches, & sign-out
supabase/
  schema.sql                      # Supabase Postgres schema, RLS policies, & 10-watch seed
wrangler.jsonc                    # Cloudflare Workers static assets & build configuration
```

---

## Running Locally

```bash
flutter pub get
flutter analyze
flutter test
flutter run -d web-server --web-port=8080 --web-hostname=127.0.0.1
```

## Deploying to Cloudflare Workers

Configured in `wrangler.jsonc` (`assets.directory: "build/web"`, `not_found_handling: "single-page-application"`):

```bash
flutter build web --release --pwa-strategy=none --no-web-resources-cdn
npx wrangler deploy
```
