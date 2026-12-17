# FDF Pointtavle

Pointtavle for klubbens hold: https://rimmen17.github.io/fdf-pointtavle/

- Ren HTML, CSS og JS i `index.html`, intet build-trin. Kører på GitHub Pages fra `main`.
- Holdene ligger i Supabase (`fdf_hold`, `fdf_admins`); opsætning i `supabase/schema.sql`.
- Alle kan se tavlen. Kun Niklas (konto i `fdf_admins`) kan logge ind via "Admin" nederst og tilføje, omdøbe, give point til og slette hold.
- Ændringer vises med det samme på alle åbne sider (Supabase Realtime). Kan lægges på hjemmeskærmen som webapp (`manifest.webmanifest`).
- Demo: tilføj `?demo` til adressen (login Niklas / demo123, gemmes kun i den browser).
