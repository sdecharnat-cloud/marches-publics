# Audit technique et recette jury — application marchés publics

Date de mise à jour : 9 décembre 2026  
Branche auditée : `ameliorations-leon-moussinac`  
Fichier principal : `index.html`  
Référentiel : RS7139, 7 compétences et 13 sous-critères Cr1 à Cr13.

## Portée et limites

Cet audit est une revue statique du code et des documents du dépôt. Le contrôle GitHub Actions vérifie la syntaxe des scripts et la présence de certains composants. Il ne prouve pas le fonctionnement dans un navigateur, l'accès réel à Supabase, la bonne extraction de chaque format ni le fonctionnement avec deux postes.

Ne pas présenter les éléments marqués « test réel requis » comme validés avant leur recette.

## Corrections réalisées le 9 décembre

- Le parcours de suivi distingue l'instruction, les questions envoyées, la réception et la complétude des réponses, l'analyse, puis la décision interne de Solsouple.
- L'ancien statut « Prêt à déposer » est ramené à un statut neutre ; il ne vaut plus décision positive.
- La décision « Décision de candidater – préparation du pli » est bloquée tant que le statut précédent n'est pas « Décision Solsouple à formaliser » ou « Aucune question à adresser – analyse finalisée », puis demande une confirmation explicite.
- Le compteur du tableau de bord est libellé « Marchés en instruction » et le suivi est présenté comme administratif, sans présumer d'une candidature.
- Le prompt DCE utilise la clé du marché sélectionné ; une référence de variable non définie a été corrigée.
- Le prompt DCE reste visible et copiable. Le bouton « Lancer l’analyse » utilise deux modes distincts : sans texte extrait ou sans code d’accès, il peut afficher l’analyse préétablie de Léon Moussinac sans appel IA ; si un code est saisi et que la fonction Supabase `analyze-dce` est déployée et configurée, il envoie les extraits à cette fonction, qui nécessite une clé OpenAI côté serveur et peut entraîner une consommation facturée. Ne pas présenter ce second mode comme gratuit ou actif tant que son déploiement et son coût n’ont pas été confirmés.
- Le courrier de questions à l'acheteur et l'analyse DCE peuvent être exportés au format Word compatible.
- La matrice de coordination Cr9 a été ajoutée au rétroplanning : intervenant, rôle, dates, contrôle, statut, preuve et commentaire. Elle est incluse dans la synchronisation partagée.
- Une fiche AAPC Cr3 structurée permet de saisir les caractéristiques de l'avis, la pièce source, la rubrique, la page et la validation humaine.
- Le suivi de conformité Cr12 permet désormais de tracer la source/article/page, le résultat, le contrôleur, la date, la correction et la preuve.
- Le module sous-traitants explicite la différence entre candidat seul, sous-traitance et groupement, ainsi que le choix prévu pour Léon Moussinac.
- La qualification des avis Cr2 invite désormais à documenter le motif de sélection ou d'écartement.
- Le rétroplanning précise les dépendances et marges, notamment l'attente de toutes les réponses de l'acheteur avant la formalisation d'une décision positive.
- Le bouton « Explorer le Drive Supabase » est réinjecté dans le tableau de bord final ; il ouvre l’explorateur des deux espaces autorisés.
- Les nouvelles preuves de dépôt sont désormais enregistrées sous `01_Marches/LEON_MOUSSINAC/04_Depots/`, comme les preuves migrées ; le libellé de l'écran précise le stockage partagé.
- Les pièces jointes de la checklist de candidature sont désormais téléversées dans `01_Marches/LEON_MOUSSINAC/03_Reponse/` ; leur téléchargement utilise le stockage partagé et non plus uniquement l'IndexedDB du poste.
- Les politiques Storage du compte jury ont été alignées sur le périmètre convenu :
  - `00_Socle_Entreprise/` et `01_Marches/LEON_MOUSSINAC/`. Le jury consulte et télécharge les pièces permanentes Solsouple / SAPOSE et les documents du marché.
- La documentation indique explicitement que le SQL doit être réexécuté dans Supabase. Il n'est pas considéré comme appliqué tant que cette opération n'a pas été faite.

## Matrice RS7139 — état de couverture

| Critère | Couverture dans l'application | Reste à démontrer |
|---|---|---|
| Cr1 — Profils de veille | Profils BOAMP / AW Solutions, recherches manuelles et accès plateformes visibles. | Captures ou preuves des filtres et alertes réellement configurés sur les plateformes ; tester la recherche BOAMP en direct. |
| Cr2 — Pertinence des avis | Registre des opportunités, statuts, actions et champ de motif de qualification / d'écartement. | Renseigner les motifs réels au regard de l'activité, des capacités, de la zone, du montant et du calendrier. |
| Cr3 — Analyse AAPC | Fiche AAPC structurée avec objet, acheteur, référence, procédure, lots, lieu, CPV, échéance, montant, plateforme, source et contrôle humain. | Renseigner la fiche à partir de l'avis réel, citer la rubrique/page et effectuer le contrôle humain. |
| Cr4 — Analyse DCE | Import, extraction, prompt visible, synthèse, anomalies, questions, export Word et courrier acheteur. | Tester PDF, DOCX et XLSX ; vérifier les sources et pages citées ; relire humainement les constats et le rapport exporté. |
| Cr5 — Pièces de candidature | Matrice de pièces, sélection par marché, pièces disponibles et fichiers rattachés. | Vérifier chaque exigence au regard du RC réel et distinguer obligatoire, conditionnel et non demandé. |
| Cr6 — Dossier dématérialisé | Dossier de marché partagé dans Supabase, explorateur en lecture seule et pièces finales / preuves accessibles. Le socle entreprise `00_Socle_Entreprise` est accessible en consultation et téléchargement au jury. | Exécuter le SQL, vérifier le transfert du socle entreprise et SAPOSE, puis tester la consultation/téléchargement des deux répertoires et la synchronisation depuis deux postes. |
| Cr7 — Formalisme de candidature | Choix DUME ou DC1/DC2 et checklist rattachée au marché. | Justifier le choix au regard du RC et contrôler que seules les pièces requises sont sélectionnées. |
| Cr8 — Forme de candidature | Le module distingue candidat seul, sous-traitance et groupement ; le cas indique Solsouple candidat unique et SAPOSE sous-traitant potentiel. | Confirmer le choix dans le RC et compléter le périmètre, les capacités et les pièces de SAPOSE si mobilisée. |
| Cr9 — Coordination | Matrice ajoutée au rétroplanning avec intervenant, responsabilité, demande, échéance, réception, contrôle et preuve. | Renseigner les contributions réellement prévues pour le cas et vérifier la synchronisation entre deux postes. |
| Cr10 — Rétroplanning | Jalons calculés depuis la date limite, responsables, cases d'avancement, dépendances et marges affichées. | Vérifier les dates réelles du RC, la date limite des questions, les délais fournisseurs et la marge de dépôt. |
| Cr11 — Dépôt électronique | Plateforme, date/heure, fichiers finaux, accusé et preuve de dépôt. | Faire un dépôt de démonstration ou une simulation clairement identifiée, puis contrôler l'accusé et son archivage. |
| Cr12 — Conformité | Checklist avec source/article/page, résultat, contrôleur, date, correction et preuve pour chaque point. | Renseigner les contrôles réellement effectués, corriger les écarts et conserver les preuves. |
| Cr13 — Chorus Pro | Registre de factures, recherche/suivi manuel, lien Chorus Pro et statuts du cycle de vie. « À recycler » reste conservé en historique mais n'est pas proposé à la sélection conformément à la consigne du 23/09/2026. | Tester le dépôt et la recherche avec des données de démonstration. Attention : la documentation officielle consultée mentionne toujours « À recycler » comme statut de renvoi en cas d'erreur destinataire ; confirmer que son exclusion de la liste de sélection reste volontaire. |

## Sécurité et espace jury Supabase

Le bucket existant `solsouple` doit rester privé. L'accès du compte jury est restreint à deux préfixes : `00_Socle_Entreprise/` et `01_Marches/LEON_MOUSSINAC/`. Le premier contient les pièces permanentes de Solsouple et SAPOSE ; le second contient le dossier de marché. L'explorateur intégré permet la navigation et le téléchargement ; il ne propose pas de suppression ni de modification de fichiers.

### Actions impératives avant validation

1. Réexécuter `supabase/jury-shared-space.sql` dans SQL Editor du projet Supabase existant.
2. Vérifier que le compte jury peut se connecter.
3. Depuis le premier poste : ouvrir l'explorateur, parcourir les dossiers autorisés, télécharger un DCE et une preuve.
4. Depuis un second poste : vérifier que les métadonnées, analyses, échéances, coordination, pièces et factures sont identiques.
5. Tester une nouvelle pièce, son téléchargement depuis le second poste et la persistance après reconnexion.
6. Vérifier les droits : aucun accès aux autres dossiers du bucket et aucune suppression par le compte jury.
7. Répéter le parcours complet sur le cas Léon Moussinac.

## Ordre conseillé pour la répétition jury

1. Veilles & opportunités : montrer un profil, les critères et la qualification d'un avis.
2. Analyse DCE : sélectionner Léon Moussinac, parcourir les pièces, lancer l'extraction, montrer le prompt, les anomalies, les questions et l'export Word.
3. Questions acheteur : montrer le courrier, enregistrer l'envoi et attendre les réponses ; ne pas afficher de décision de candidature positive avant leur réception et leur analyse.
4. Organisation : montrer la matrice Cr9 et le rétroplanning Cr10.
5. Fiche entreprise et sous-traitants : vérifier les capacités et pièces de Solsouple / SAPOSE.
6. Contrôle & dépôt : montrer la matrice des pièces, les contrôles, le pli et la preuve.
7. Chorus Pro : montrer les champs, le lien et la procédure de recherche/suivi d'une facture.

## Réserve de validation

La réussite de GitHub Actions ne vaut pas recette fonctionnelle. Tant que les tests Supabase, les deux postes et le parcours complet ne sont pas exécutés, l'application reste « techniquement contrôlée, recette jury en attente ».
