# Mise en service de l'espace jury — projet Supabase existant

Cette configuration réutilise le projet Supabase déjà en place et le bucket existant `solsouple`.
Ne pas créer de nouveau projet ni de nouveau bucket.

## 1. SQL déjà exécuté

Le script canonique est `supabase/jury-shared-space.sql`.
Il crée `public.jury_shared_state`, active RLS et restreint la lecture/écriture des données ainsi que l'accès au bucket `solsouple` au compte jury dédié dont l'UID est indiqué dans le script. Le bucket existant est conservé et forcé en privé.

**Action requise après la mise à jour des politiques :** réexécuter le script canonique dans SQL Editor pour remplacer les anciennes règles qui autorisaient tous les utilisateurs authentifiés. Cette opération ne supprime ni la table ni les fichiers.

## 2. Vérifier le bucket existant

Dans **Storage > Buckets > solsouple**, vérifier que la visibilité est **Private**.
Ne pas créer un autre bucket. Les accès des membres connectés sont encadrés par les politiques SQL.

## 3. Compte de démonstration du jury

Un utilisateur de démonstration a été créé dans **Authentication > Users**.
Les identifiants doivent être communiqués uniquement aux personnes autorisées, par un canal séparé. Ne jamais les inscrire dans le code ou dans le dépôt GitHub.

Pour une démonstration avec un identifiant partagé, tous les membres du jury utilisent ce compte. Pour une utilisation réelle, préférer un compte distinct par personne.

## Fonctionnement prévu

- Connexion via Supabase Auth ; aucun mot de passe n'est stocké dans le code source.
- Données métier partagées dans `jury_shared_state`, avec rafraîchissement périodique entre postes.
- Fichiers DCE, pièces Solsouple, pièces SAPOSE et preuves de dépôt dans le bucket existant `solsouple`.
- Les anciens fichiers présents dans IndexedDB sur le poste qui se connecte sont transférés vers le bucket lorsqu'ils sont retrouvés.
- Les données d'accès aux plateformes d'achat ne sont pas incluses dans la synchronisation partagée.

## Limites à valider avant ouverture au jury

La synchronisation JSON partagée utilise un enregistrement commun : éviter les modifications simultanées du même écran par plusieurs membres. Le dernier enregistrement peut remplacer une modification concurrente.
Le test final doit être réalisé avec deux navigateurs ou deux ordinateurs : connexion, navigation dans l'explorateur, lecture et téléchargement d'un DCE, ajout/téléchargement d'un document, modification d'une échéance et vérification de la facturation.
La mise en ligne GitHub Pages et le test réel Supabase restent des opérations distinctes du commit sur la branche.
