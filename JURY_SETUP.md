# Mise en service de l'espace jury — projet Supabase existant

Cette configuration réutilise le projet Supabase déjà en place et le bucket existant `solsouple`.
Ne pas créer de nouveau projet ni de nouveau bucket.

## 1. Script SQL canonique à appliquer

Le script canonique est `supabase/jury-shared-space.sql`.
Il crée `public.jury_shared_state`, active RLS et restreint la lecture/écriture des données ainsi que l'accès au bucket `solsouple` au compte jury dédié dont l'UID est indiqué dans le script. Le bucket existant est conservé et forcé en privé. Le seul chemin Storage autorisé au compte jury est `01_Marches/LEON_MOUSSINAC/`. Le dossier permanent `00_Socle_Entreprise/` reste exclu de son périmètre.

**Action requise :** exécuter de nouveau la version actuelle du script dans Supabase > SQL Editor. Les règles précédentes ne correspondaient pas au chemin jury convenu. Le script limite désormais le compte jury au seul dossier `01_Marches/LEON_MOUSSINAC/`. Cette opération remplace les anciennes politiques et ne supprime ni la table ni les fichiers. Tant que ce SQL n'a pas été exécuté, l'accès Storage du jury n'est pas validé.

## 2. Vérifier le bucket existant

Dans **Storage > Buckets > solsouple**, vérifier que la visibilité est **Private**.
Ne pas créer un autre bucket. Les accès des membres connectés sont encadrés par les politiques SQL.

## 3. Compte de démonstration du jury

Un utilisateur de démonstration a été créé dans **Authentication > Users**.
Les identifiants doivent être communiqués uniquement aux personnes autorisées, par un canal séparé. Ne jamais les inscrire dans le code ou dans le dépôt GitHub.

Pour une démonstration avec un identifiant partagé, tous les membres du jury utilisent ce compte. Pour une utilisation réelle, préférer un compte distinct par personne.

## Structure de classement conservée

- `00_Socle_Entreprise/` : bibliothèque permanente Solsouple, conservée hors accès jury :
  - `01_Presentation_entreprise/`
  - `02_References_clients/`
  - `03_KBIS/`
  - `04_RIB/`
  - `05_Attestation_URSSAF/`
  - `06_Attestation_fiscale/`
  - `07_Compte_resultat/`
  - `08_Assurance/`
  - `09_Memoire_technique_Base/`
  - `10_Sous_traitant/`
  - `11_DUME_Generique/`
- `01_Marches/LEON_MOUSSINAC/` : dossier de démonstration partagé, seul répertoire visible par le compte jury ; les sous-dossiers DCE, suivi, réponse et dépôt sont créés par l'application.
- `01_Marches/LEON_MOUSSINAC/` : dossier de démonstration partagé, seul répertoire visible par le compte jury.

## Fonctionnement prévu

- Connexion via Supabase Auth ; aucun mot de passe n'est stocké dans le code source.
- Données métier partagées dans `jury_shared_state`, avec rafraîchissement périodique entre postes.
- Fichiers DCE, suivi, réponses et preuves de dépôt sous `01_Marches/LEON_MOUSSINAC/`.
- Le socle permanent entreprise et les justificatifs de référence SAPOSE restent sous `00_Socle_Entreprise/` et ne sont pas accessibles au compte jury. Les copies nécessaires à une candidature doivent être jointes au dossier du marché. Les bibliothèques de référence entreprise et SAPOSE dans l'application sont locales et ne sont pas synchronisées avec le compte jury.
- Les anciens fichiers DCE, réponses et preuves de dépôt présents dans IndexedDB sont transférés vers le dossier du marché lorsqu'ils sont retrouvés. Les bibliothèques permanentes entreprise et SAPOSE restent locales / dans le socle `00_Socle_Entreprise` et ne sont pas synchronisées avec le jury.
- Les données d'accès aux plateformes d'achat ne sont pas incluses dans la synchronisation partagée.

## Limites à valider avant ouverture au jury

La synchronisation JSON partagée utilise un enregistrement commun : éviter les modifications simultanées du même écran par plusieurs membres. Le dernier enregistrement peut remplacer une modification concurrente. La matrice de coordination Cr9 est également synchronisée dans cet enregistrement.
Le test final doit être réalisé avec deux navigateurs ou deux ordinateurs : connexion, navigation dans l'explorateur du seul dossier Léon Moussinac, lecture et téléchargement d'un DCE, ajout/téléchargement d'un fichier final du pli et d'une preuve de dépôt, modification d'une échéance et vérification de la facturation.
La mise en ligne GitHub Pages et le test réel Supabase restent des opérations distinctes du commit sur la branche.
