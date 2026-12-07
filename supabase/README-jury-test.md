# Mise en service de l'espace jury — Léon Moussinac

## À conserver
- Projet Supabase existant : `tmcjhhdxpvygqxrcbptx`
- Bucket existant : `solsouple` (privé)
- Compte Auth jury déjà créé
- Ne pas créer un nouveau projet, un nouveau bucket ou un nouveau compte.

## Étape SQL à effectuer dans Supabase
1. Ouvrir le projet existant, puis **SQL Editor**.
2. Ouvrir le fichier `supabase/jury-shared-space.sql` de cette branche.
3. Copier son contenu intégral dans une nouvelle requête SQL.
4. Exécuter le script.
5. Vérifier que l'exécution se termine sans erreur.

Le script configure la table de données partagées et les politiques RLS/Storage. Il conserve le bucket et limite le compte jury au chemin `01_Marches/LEON_MOUSSINAC/`. Le compte jury ne reçoit pas de droit de suppression des objets.

## Tests indispensables avant toute mise en production
1. Ouvrir la version de test de l'application et se connecter avec le compte jury.
2. Vérifier que l'état partagé se charge sans message d'erreur.
3. Déposer un petit PDF de test depuis le poste A.
4. Ouvrir l'application sur le poste B avec le même compte jury et vérifier que le PDF apparaît et se télécharge.
5. Modifier une donnée de l'application sur le poste A, puis vérifier sa mise à jour sur le poste B.
6. Vérifier qu'un autre chemin du bucket n'est pas accessible avec le compte jury.
7. Vérifier qu'aucune suppression n'est possible depuis le compte jury.

## État connu
La validation automatique du JavaScript et des marqueurs d'intégration est réussie sur la branche de test. Cela ne remplace pas les essais réels avec Supabase et deux postes. Ne pas fusionner ni publier avant leur réussite.
