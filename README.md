# Cerbère Event

App de gestion pour sociétés d'événementiel et de location de sono : parc de matériel, sorties/retours, devis, agenda, bénévoles (billetterie, bar), compteur d'entrées, packs tout compris, vitrine client, chat d'équipe.

- `prototype/` : version actuelle (page unique, publiée comme Artifact Claude).
- `supabase/schema.sql` : base **multi-sociétés** (SaaS) avec comptes et règles d'accès (RLS).
- `docs/ROLES.md` : qui voit quoi. `docs/SAAS.md` : offre mensuelle pour d'autres sociétés.

## Étapes pour passer en vraie appli
1. Créer un projet Supabase, exécuter `supabase/schema.sql`.
2. Reprendre l'interface du prototype en remplaçant le stockage `put/patch/drop` par Supabase.
3. Brancher Stripe (abonnement ~15 €/mois par société) : voir `docs/SAAS.md`.
