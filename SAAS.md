# Louer l'appli à d'autres sociétés

- Une **société (tenant)** = un espace isolé : son matériel, ses devis, son équipe, sa vitrine, son logo.
- Parcours : inscription → création de l'espace (nom, logo, TVA) → essai → abonnement Stripe (~15 €/mois) → invitation des bénévoles.
- Isolation : chaque table porte `company_id`; les règles RLS ne laissent lire que sa société.
- Facturation : Stripe Checkout + webhook qui met à jour `companies.plan_status`; accès coupé si impayé.
- Super-admin Cerbère : liste des sociétés, statut d'abonnement, support.
