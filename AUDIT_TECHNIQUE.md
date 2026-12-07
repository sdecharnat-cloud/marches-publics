# Audit technique — marches-publics

Date : 7 décembre 2026  
Branche : `ameliorations-leon-moussinac`  
Fichier audité : `index.html`

## Conclusion

La version actuellement présente sur la branche ne doit pas encore être considérée comme une application fiable ni comme une base prête à enrichir sans réparation préalable. Le fichier contient des fragments de consignes de copier-coller et des blocs de code incomplets ou incohérents. La priorité est de restaurer un HTML/JavaScript exécutable, puis de compléter les parcours métier.

## Constats vérifiés dans le code

1. **Contenu éditorial injecté dans le JavaScript** : le fichier contient des lignes telles que « Utilisez le code avec précaution », « Étape 3 : Coller le Bloc 2 », des consignes GitHub et des délimiteurs Markdown ```javascript. Ces éléments ne sont pas du code de l'application et rendent le script invalide lorsqu'ils se trouvent dans le bloc JavaScript.
2. **Recherche BOAMP — régression par rapport à V12** : dans V12, la fonction `searchBoampMarkets()` appelle bien l'endpoint `https://www.boamp.fr/api/explore/v2.1/catalog/datasets/boamp/records?limit=100`, lit `data.results`, filtre les avis sur les mots-clés métier et conserve les marchés déjà suivis sans écraser leurs statuts/actions. Dans la version actuelle de `marches-publics`, cet appel a été remplacé par `fetch('boamp.fr')`, qui est invalide. Il faut rétablir l'endpoint V12 et conserver sa logique de dédoublonnage et de mise à jour.
3. **DCE** : les données de synthèse, anomalies, questions et pièces exigées sont stockées dans `localStorage`. Les fichiers importés sont enregistrés sous forme de métadonnées (nom et taille) uniquement ; leur contenu binaire n'est pas conservé.
4. **Suivi des marchés** : la base de marchés est enregistrée dans `localStorage`. Le tableau de bord ne reprend que les statuts « En cours de traitement » et « À qualifier » ; les autres situations et étapes du cycle ne sont pas représentées.
5. **Rétroplanning** : les jalons affichés sont essentiellement statiques et préremplis, notamment pour le cas Léon Moussinac. Ils ne constituent pas encore un planning piloté par les dates et actions réellement saisies.
6. **Contrôle et dépôt** : la checklist comporte des cases précochées par défaut et ne distingue pas suffisamment « prêt à déposer », « dépôt effectué » et « preuve de dépôt enregistrée ». Les documents de la bibliothèque sont actuellement des métadonnées d'exemple.
7. **Facturation** : le registre Chorus Pro repose sur `localStorage` et contient une facture d'exemple. Il n'est pas relié à un dossier de marché ni à un suivi détaillé des dates de paiement. Les libellés de statuts doivent être revus selon la terminologie convenue avec l'utilisatrice ; ne pas réintroduire « À recycler » ni « À corriger ».
8. **Fiche entreprise** : la fonction `saveCompanyFromForm` contient des accès erronés à plusieurs champs (par exemple `('co-siret').value` au lieu de sélectionner l'élément DOM). Les identifiants de champs doivent être vérifiés avant correction.
9. **Données d'exemple** : le code embarque une entreprise, des références, des marchés et des factures d'exemple. Ces données ne doivent pas être confondues avec les données réelles d'une entreprise utilisatrice.

## Ordre de correction proposé

1. Nettoyer les fragments Markdown et les instructions de collage du fichier, puis vérifier la syntaxe et le chargement de l'application.
2. Vérifier tous les formulaires, boutons, identifiants DOM et fonctions appelées.
3. Mettre en place un modèle de données unique par marché : suivi provisoire, questions acheteur et historique, décision GO/NO GO/report, rétroplanning, dossier de réponse, dépôt et preuve.
4. Relier le tableau de bord aux données réelles des modules, sans double saisie.
5. Relier les factures à un marché et suivre dépôt, statut retourné, rejet/suspension, échéance et paiement, sans prétendre à une intégration API Chorus Pro inexistante.
6. Tester les parcours de bout en bout sur la branche avant toute proposition de fusion dans `main`.

## Limites de cet audit

Cet audit est une lecture statique du fichier GitHub et une comparaison ciblée avec le fichier V12 conservé dans les sources de travail. Le code V12 contient bien l'endpoint BOAMP ci-dessus. Aucun test navigateur réel ni test réseau de l'API n'a encore été exécuté. Les fonctions ne doivent donc pas être qualifiées de « validées » tant que ces tests n'ont pas été réalisés.
