# Déploiement du moteur d’analyse DCE

Cette fonction est préparée dans `supabase/functions/analyze-dce/index.ts`. Elle n'est pas déployée automatiquement par GitHub Pages.

## Prérequis

- Accès administrateur au projet Supabase `tmcjhhdxpvygqxrcbptx`
- Supabase CLI installé et authentifié
- Une clé API OpenAI active
- Un code d'accès de démonstration robuste à communiquer uniquement aux personnes autorisées

## 1. Configurer les secrets côté serveur

Dans Supabase > Edge Functions > Secrets, créer :

- `OPENAI_API_KEY` : clé API OpenAI. Ne jamais la placer dans `index.html`.
- `ANALYSIS_ACCESS_CODE` : code secret partagé pour autoriser l'utilisation de la fonction.

## 2. Déployer la fonction

Depuis la racine du dépôt, avec la CLI Supabase :

```bash
supabase login
supabase link --project-ref tmcjhhdxpvygqxrcbptx
supabase secrets set OPENAI_API_KEY=VOTRE_CLE_OPENAI ANALYSIS_ACCESS_CODE=VOTRE_CODE_DEMO
supabase functions deploy analyze-dce --no-verify-jwt
```

Le code d'accès partagé est une protection minimale pour une démonstration. Pour une mise en production, remplacer ce mécanisme par une authentification individuelle Supabase, des quotas et une journalisation.

## 3. Fonctionnement

1. L'utilisateur extrait le texte des pièces dans l'application.
2. Le bouton « Lancer l’analyse » envoie les extraits à la fonction Edge.
3. La fonction appelle l'API OpenAI côté serveur et exige une réponse structurée.
4. L'application renseigne la synthèse, les incohérences, les questions et le projet de mail.
5. Les résultats sont sauvegardés dans le stockage local du navigateur par marché.

La fonction refuse les requêtes sans code d'accès, sans pièces exploitables ou dépassant 180 000 caractères. Elle impose que Solsouple reste le candidat principal et que SAPOSE soit uniquement un sous-traitant complémentaire, sur compétences justifiées.

## 4. Vérifications avant la démonstration

- Déployer la fonction et vérifier son statut dans Supabase.
- Tester un dossier DCE avec des pièces textuelles.
- Vérifier que les sources mentionnées dans l'analyse existent bien dans les pièces.
- Vérifier le projet de mail et le rapport Word avant toute utilisation.
- Ne pas présenter une analyse automatique comme validée tant que ces tests n'ont pas été réalisés.

## Limites actuelles

- Les résultats d'analyse sont enregistrés localement dans le navigateur, pas encore dans une table Supabase partagée.
- Le code d'accès partagé est un mécanisme temporaire de démonstration.
- Les documents scannés sans OCR ne peuvent pas être analysés à partir d'un texte vide.
