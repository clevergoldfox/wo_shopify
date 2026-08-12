# NAC & NAD+ Combinados — Shopify page rebuild

A rebuild of `https://thestandardlab.com/en-us/products/nac-nad-combinados` as a
drop-in Shopify Online Store 2.0 product template.

The original page runs on the **Elixir 1.6.2** theme with a template suffix of
`nac-600mg-spanish`. Rather than reproduce Elixir's proprietary section files,
this package rebuilds the same 15 sections as **standalone, theme-agnostic
sections** with their own CSS and JS. They work on Dawn and any OS 2.0 theme,
and every string is editable in the theme editor.

---

## 1. What's in here

```
shopify-nac-nad-page/
├── assets/
│   ├── tsl-page.css              # all section styles + design tokens
│   └── tsl-page.js               # gallery, accordions, tabs, counters, countdown
├── snippets/
│   └── tsl-icon.liquid           # shared inline SVG icons
├── sections/
│   ├── tsl-product-details.liquid    # gallery + buy box + tabs + collapsibles
│   ├── tsl-ticker.liquid             # blue scrolling marquee
│   ├── tsl-ingredients.liquid        # "4 Beneficios Clínicamente Estudiados"
│   ├── tsl-stats.liquid              # animated % counters
│   ├── tsl-image-text.liquid         # image + heading/paragraph/list/accordion/button
│   ├── tsl-roadmap.liquid            # "Su Viaje Hacia un Usted Mejor" timeline
│   ├── tsl-benefits-grid.liquid      # 4-up icon grid (used twice)
│   ├── tsl-product-benefits.liquid   # "No Es un Suplemento de NAC Cualquiera"
│   ├── tsl-comparison.liquid         # Nosotros vs Otros table
│   ├── tsl-review-carousel.liquid    # review image slider
│   ├── tsl-testimonials.liquid       # 4 customer stories
│   ├── tsl-guarantee.liquid          # 30-day guarantee block
│   ├── tsl-faq.liquid                # accordion FAQ + FAQPage JSON-LD
│   ├── tsl-announcement-promo.liquid # "BUY 2 GET 1 FREE THIS SUMMER" bar
│   └── tsl-countdown-bar.liquid      # "SUMMER BLOWOUT SALE" countdown bar
├── templates/
│   └── product.nac-600mg-spanish.json  # section order + all copy, pre-filled
├── images/                        # 29 images pulled from the live page
└── CONTENT.md                     # every string on the page, section by section
```

Everything in `templates/product.nac-600mg-spanish.json` is pre-populated with
the live page's real copy. Only the images need to be re-pointed after upload
(see step 4).

---

## 2. Install the files

**Option A — Shopify CLI (recommended)**

```bash
shopify theme dev --store your-store.myshopify.com
# copy assets/, snippets/, sections/, templates/ into your theme directory first
shopify theme push --only assets/tsl-page.css \
                   --only assets/tsl-page.js \
                   --only snippets/tsl-icon.liquid \
                   --only sections/tsl-*.liquid \
                   --only templates/product.nac-600mg-spanish.json
```

**Option B — Admin UI**

`Online Store → Themes → ⋯ → Edit code`, then add each file into the matching
folder using the same filenames. Add `assets/` and `snippets/` first, then
`sections/`, then the template JSON last — the template references the sections
by filename, so it errors if they aren't there yet.

---

## 3. Set up the product

The template drives the buy box from the real Shopify product, so create it
first. From the live product data:

| Field | Value |
|---|---|
| Title | `NAC & NAD+ Combinados` |
| Handle | `nac-nad-combinados` |
| Vendor | `The Standard Lab` |
| Option name | `Group` |
| Template suffix | `nac-600mg-spanish` |

Variants:

| Option value | Price | SKU |
|---|---|---|
| Buy One | 34.99 | `STANL-A300754-1X` |
| Buy 2 Get 1 FREE | 59.99 | `STANL-A300754-3X` |
| Buy 3 Get 2 FREE | 84.99 | `STANL-A300754-5X` |

Then set **Theme template → `nac-600mg-spanish`** in the product's Online Store
section.

> The original also has a subscription selling plan group attached (≈15% off
> the second delivery). That's app/plan configuration, not template code — set
> it up in `Products → Subscriptions` if you want it back. The bundle selector
> in `tsl-product-details` reads whatever variants exist, so it adapts either
> way.

---

## 4. Upload the images

Upload everything in `images/` to `Content → Files`, then attach them:

**Product gallery** (add in this order to the product itself):
`PRODUCT_SALE.png`, `DTC_35_-_V2.png`, `DTC_35_-_V5.png`, `DTC_35_-_V3.png`,
`DTC_35_-_V4.png`, `DTC_35_-_V7.png`, `DTC_35_-_V6.png`, `DTC_35_-_V8.png`,
`DTC_35_-_V9.png`, `DTC_35_-_V10.png`

**Section images** (pick these in the theme editor):

| Section | Setting | Image |
|---|---|---|
| Ingredient cards | Card 1–4 images | `Gemini_Generated_Image_agrq3gagrq3gagrq.png`, `Gemini_Generated_Image_ea6sdiea6sdiea6s.png`, `Gemini_Generated_Image_yjdtsvyjdtsv1yjdt.jpg`, `coconut-oil_1.jpg` |
| Statistics | Image | `image_9.png` |
| Image with text (filter story) | Image | `image_5.png` |
| Benefits grid (daily) | Icons | `liver_1.png`, `brain_3.png`, `red-blood-cells.png`, `beer.png` |
| Product benefits | Image | `image_3.png` |
| Image with text (why switching) | Image | `image_4.png` |
| Review carousel | Slides 1–4 | `image_7.png`, `image_8.png`, `image_2.png`, `image_6.png` |
| Guarantee / PDP badge | Seal | `warranty_4.png` |

Image settings are intentionally left blank in the template JSON — Shopify
stores them as `shopify://` references that only resolve once the file exists in
*your* store, so they can't be hardcoded ahead of the upload.

---

## 5. Add the two header bars

The promo bar and countdown bar live in the **header group**, not the product
template, so they show on every page. Open `sections/header-group.json` in your
theme and add these two entries, putting them first in `order`:

```json
"tsl_promo": {
  "type": "tsl-announcement-promo",
  "settings": {
    "text": "BUY 2 GET 1 FREE THIS SUMMER",
    "bg": "#0f2945",
    "text_color": "#ffffff"
  }
},
"tsl_countdown": {
  "type": "tsl-countdown-bar",
  "settings": {
    "label": "SUMMER BLOWOUT SALE",
    "hours": 24,
    "bg": "#1a5fc8",
    "text_color": "#ffffff"
  }
}
```

The countdown is a rolling 24-hour timer stored in `sessionStorage` — the same
evergreen-urgency pattern the original used, rather than a fixed end date.

---

## 6. Fonts

The original sets **Space Grotesk** for headings and body (headings at weight
800), with Assistant as the accent face. Set that under `Theme settings →
Typography`, or add this to your theme's `<head>` if your theme doesn't offer
it:

```liquid
{{ 'https://fonts.googleapis.com' | preconnect_tag: crossorigin: true }}
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Space+Grotesk:wght@400;600;700&display=swap">
```

`tsl-page.css` falls back through Assistant → system sans, so the page stays
readable if the font never loads.

### Colour tokens

Defined at the top of `assets/tsl-page.css` — change them there once and every
section follows:

| Token | Value | Used for |
|---|---|---|
| `--tsl-navy` | `#0f2945` | headings, product title, primary text |
| `--tsl-blue` | `#1a5fc8` | ticker, timeline, badges, button border |
| `--tsl-blue-light` | `#2bb2fd` | add-to-cart fill |
| `--tsl-ink` | `#121212` | section headings |
| `--tsl-muted` | `#666666` | body copy |
| `--tsl-grey` | `#f8f8f8` | roadmap / guarantee background |
| `--tsl-grey-2` | `#f2f2f2` | comparison background, borders |

---

## 7. Section order

Matches the live page top to bottom:

1. Product details (gallery, buy box, tabs, collapsibles)
2. Scrolling ticker
3. Ingredient cards — *4 Beneficios Clínicamente Estudiados*
4. Statistics — *Lo que Más de 69,708 Clientes Están Experimentando*
5. Image with text — *El Filtro de su Cuerpo No Ha Sido Cambiado en Décadas*
6. Roadmap — *Su Viaje Hacia un Usted Mejor*
7. Benefits grid — *Siéntete mejor cada día*
8. Product benefits — *No Es un Suplemento de NAC Cualquiera*
9. Image with text — *¿POR QUÉ LA GENTE ESTÁ CAMBIANDO?*
10. Comparison — *¿Por Qué Elegir The Standard Lab?*
11. Review carousel — *Historias Reales, Resultados Reales*
12. Testimonials — *Cifras reales. Alivio real.*
13. Benefits grid — *Ingredientes Limpios. Sin Tonterías.*
14. Guarantee — *Garantía de Devolución de Dinero de 30 Días*
15. FAQ — *Preguntas Frecuentes*

---

## 8. Notes and differences from the original

- **Rebuilt, not extracted.** The original section Liquid is server-side and
  isn't downloadable; only the rendered HTML is. These sections reproduce that
  rendered output with clean markup and my own CSS. Layout, copy, colours,
  spacing and behaviour match; the underlying class names do not.
- **Carousels are CSS/vanilla JS.** The original used Swiper for the review
  slider. This uses CSS scroll-snap — same feel, no extra dependency.
- **Sticky ATC bar and cart drawer** are theme-level features on the original
  and are left to whatever your theme provides.
- **Third-party apps** on the live page (Judge.me review stars, the shipping
  protection upsell at $5.00, the `Elevate Commerce Ventures LLC` footer) are
  not part of this template — reinstall those apps if you need them.
- **`{% form 'product' %}`** posts to `/cart/add` normally, so it works with
  whatever cart drawer or cart page your theme ships.
- **Compliance:** the page makes structured health claims and carries the
  disclaimer *"Results may vary from person to person. This product is not
  intended to diagnose, treat, cure, or prevent any disease."* Keep that
  disclaimer on the page — it's currently in the theme footer, not in these
  sections.
