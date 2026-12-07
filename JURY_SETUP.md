# Mise en service de l'espace jury — projet Supabase existant

Cette configuration réutilise le projet Supabase déjà en place et le bucket existant `solsouple`.
Ne pas créer de nouveau projet ni de nouveau bucket.

## 1. Exécuter le SQL

Dans le projet Supabase `tmcjhhdxpvygqxrcbptx` :
1. Ouvrir **SQL Editor**.
2. Ouvrir le fichier `supabase/jury_shared_state.sql` de cette branche.
3. Copier tout son contenu dans une nouvelle requête SQL et cliquer **Run**.

Le script crée la table `public.jury_shared_state`, active RLS et autorise les utilisateurs authentifiés à accéder à l'état partagé et aux objets du bucket `solsouple`. Il ne supprime aucun fichier.

## 2. Vérifier le bucket déjà existant

Dans **Storage > Buckets > solsouple**, vérifier que la visibilité est **Private**.
Ne pas créer un autre bucket. Les accès des membres connectés sont encadrés par les politiques SQL.

## 3. Créer le compte de démonstration du jury

Dans **Authentication > Users**, ajouter un utilisateur avec une adresse e-mail de démonstration et un mot de passe dédié.
Communiquer ces identifiants au jury par un canal séparé. Ne jamais les inscrire dans le code ou dans le dépôt GitHub.

Pour une démonstration avec un identifiant partagé, tous les membres du jury utilisent ce compte. Pour une utilisation réelle, préférer un compte distinct par personne.

## Fonctionnement prévu

- Connexion via Supabase Auth (aucun mot de passe dans le code source).
- Données métier partagées dans `jury_shared_state`, avec rafraîchissement périodique entre postes.
- Fichiers DCE, pièces Solsouple, pièces SAPOSE et preuves de dépôt dans le bucket existant `solsouple`.
- Les anciens fichiers présents dans IndexedDB sur le poste qui se connecte sont transférés vers le bucket lorsqu'ils sont retrouvés.
- Les données d'accès aux plateformes d'achat ne sont pas incluses dans la synchronisation partagée.

## Limites à valider avant ouverture au jury

La synchronisation JSON partagée utilise un enregistrement commun : éviter les modifications simultanées du même écran par plusieurs membres. Le dernier enregistrement peut remplacer une modification concurrente.
Le test final doit être réalisé avec deux navigateurs ou deux ordinateurs : connexion, lecture d'un DCE, ajout/téléchargement d'un document, modification d'une échéance et vérification de la facturation.
La mise en ligne GitHub Pages et le test réel Supabase restent des opérations distinctes du commit sur la branche.
