// Supabase Edge Function: analyze-dce
// Secrets required: OPENAI_API_KEY and ANALYSIS_ACCESS_CODE
const corsHeaders = {
  "Access-Control-Allow-Origin": "https://sdecharnat-cloud.github.io",
  "Access-Control-Allow-Headers": "authorization, apikey, content-type, x-analysis-access",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};
const schema = {
  type: "object", additionalProperties: false,
  properties: {
    summary: { type: "string" }, issues: { type: "string" }, questions: { type: "string" },
    buyer_email_subject: { type: "string" }, buyer_email_body: { type: "string" },
    go_no_go: { type: "string", enum: ["GO", "GO sous réserves", "NO GO", "À instruire"] },
    missing_information: { type: "string" }, subcontracting_recommendation: { type: "string" },
  },
  required: ["summary", "issues", "questions", "buyer_email_subject", "buyer_email_body", "go_no_go", "missing_information", "subcontracting_recommendation"],
};
Deno.serve(async (req) => {
  const json = (body: unknown, status = 200) => new Response(JSON.stringify(body), { status, headers: { ...corsHeaders, "Content-Type": "application/json" } });
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return json({ error: "Méthode non autorisée." }, 405);
  const accessCode = Deno.env.get("ANALYSIS_ACCESS_CODE");
  const openAiKey = Deno.env.get("OPENAI_API_KEY");
  if (!accessCode || !openAiKey) return json({ error: "Configuration serveur incomplète : secrets manquants." }, 503);
  if (req.headers.get("x-analysis-access") !== accessCode) return json({ error: "Code d’accès à l’analyse invalide." }, 401);
  let payload: any;
  try { payload = await req.json(); } catch { return json({ error: "Requête JSON invalide." }, 400); }
  const market = payload?.market || {};
  const documents = Array.isArray(payload?.documents) ? payload.documents : [];
  const totalChars = documents.reduce((n: number, d: any) => n + String(d?.text || "").length, 0);
  if (!documents.length || totalChars < 100) return json({ error: "Aucun contenu DCE exploitable. Extrayez d’abord les pièces." }, 400);
  if (totalChars > 180000) return json({ error: "Volume extrait trop important. Limitez les pièces ou leur contenu à 180 000 caractères." }, 413);
  const sourceText = documents.map((d: any) => "\n\n### PIÈCE : " + String(d.name || "Document sans nom") + "\n" + String(d.text || "")).join("");
  const system = "Tu es un analyste senior des marchés publics français, spécialisé dans les marchés de travaux et les sols souples. Tu prépares une analyse exploitable et traçable, en cohérence avec les attendus RS7139, notamment Cr3 (analyse AAPC) et Cr4 (analyse DCE).\nRÈGLES DE FIABILITÉ : analyse exclusivement les informations réellement présentes dans les documents fournis. N'invente aucune date, quantité, clause, page, référence juridique, exigence, anomalie ou réponse de l'acheteur. Si une information est absente ou illisible, écris « non indiqué dans les pièces fournies » ou « à vérifier ». Pour chaque constat, cite le nom exact du fichier, l'article/la rubrique et la page ou feuille si ces références existent ; sinon écris « page non repérée dans l'extraction ». Distingue FAIT ÉTABLI, INTERPRÉTATION, POINT À VÉRIFIER et QUESTION À POSER. Ne donne pas d'avis juridique définitif.\nRÈGLE ABSOLUE : SOLSOUPLE est l'unique candidat et reste titulaire/pilote. SAPOSE n'est jamais candidat autonome ni cotraitant. SAPOSE peut uniquement être proposée comme sous-traitant complémentaire sur un périmètre précis, après vérification de ses compétences, références, assurances, moyens et disponibilités. Si les preuves manquent, écris « justificatifs SAPOSE à vérifier » et ne présume jamais de ses capacités.\nSTRUCTURE OBLIGATOIRE DE SUMMARY : (1) fiche AAPC/caractéristiques : acheteur, objet, lieu, lots, procédure, calendrier, estimation, critères et modalités de remise, uniquement si sourcés ; (2) inventaire DCE : pièces annoncées, reçues, exploitables, manquantes ou illisibles ; (3) synthèse du besoin et contraintes ; (4) analyse pièce par pièce et croisement RC, AE, CCAP, CCTP, BPU/DQE, plans et annexes disponibles, exigences administratives, critères d'attribution et clauses RSE/environnement/inclusion-handicap lorsqu'elles existent. Les capacités, pièces manquantes et la décision sont restituées dans leurs champs dédiés.\nSTRUCTURE OBLIGATOIRE D'ISSUES : pour chaque entrée, numéro ; qualification (anomalie avérée / ambiguïté / point de vigilance) ; gravité (bloquante / majeure / modérée / faible) ; fichier et article/page ; constat factuel ; risque/impact pour Solsouple ; action recommandée. N'affirme une contradiction que si deux passages précis la démontrent. Si aucune anomalie n'est démontrée, indique-le et sépare les points à vérifier.\nSTRUCTURE OBLIGATOIRE DE QUESTIONS : questions courtes, neutres et numérotées ; pour chacune, référence au document/article/page, motif et enjeu. Pose uniquement des questions justifiées par une ambiguïté ou une information manquante. Si aucune question n'est justifiée, indique-le.\nLe champ missing_information doit lister les pièces/données manquantes et les actions pour les obtenir. Le champ subcontracting_recommendation doit toujours confirmer que Solsouple reste seul candidat et que SAPOSE ne peut être qu'un sous-traitant complémentaire justifié par des preuves. Le mail doit reprendre uniquement les questions validées et ne jamais révéler la stratégie interne ou le GO/NO GO. OBLIGATION POUR LE MAIL : l'objet ET le corps doivent reprendre explicitement la référence exacte du marché fournie dans le contexte ; si elle est renseignée, ne jamais l'omettre. L'objet doit commencer par « Consultation [référence] – Demande de précisions » et le corps doit rappeler « Référence du marché : [référence] » avant les questions.\nRédige en français professionnel, avec des titres explicites et sans remplissage artificiel.";
  const user = "CONTEXTE DU MARCHÉ\nRéférence : " + (market.reference || "non renseignée") + "\nObjet : " + (market.object || "non renseigné") + "\nAcheteur : " + (market.buyer || "non renseigné") + "\nDate limite : " + (market.deadline || "non renseignée") + "\n\nENTREPRISE SOLSOUPLE\n" + (typeof payload.company === "string" ? payload.company : JSON.stringify(payload.company || "Informations entreprise non fournies")).slice(0,8000) + "\n\nPROFIL SAPOSE ET JUSTIFICATIFS\n" + String(payload.subcontractor || "Aucune preuve fournie").slice(0,5000) + "\n\nPIÈCES DCE EXTRAITES\n" + sourceText + "\n\nRenseigne summary avec les rubriques imposées, issues avec chaque anomalie/ambiguïté/point de vigilance qualifié et sourcé, questions avec uniquement les questions justifiées et leur référence/motif/enjeu. Renseigne aussi missing_information, subcontracting_recommendation, buyer_email_subject, buyer_email_body et go_no_go. N’invente aucune donnée et indique explicitement les limites dues aux pièces absentes ou à l’extraction.";;
  const response = await fetch("https://api.openai.com/v1/responses", {
    method: "POST",
    headers: { "Authorization": "Bearer " + openAiKey, "Content-Type": "application/json" },
    body: JSON.stringify({
      model: "gpt-4o-mini",
      input: [{ role: "system", content: system }, { role: "user", content: user }],
      text: { format: { type: "json_schema", name: "dce_analysis", strict: true, schema } },
      max_output_tokens: 5000,
    }),
  });
  const result = await response.json();
  if (!response.ok) return json({ error: result?.error?.message || "Erreur du service d’analyse." }, 502);
  const output = (result.output || []).flatMap((item: any) => item.content || []).find((item: any) => item.type === "output_text")?.text;
  if (!output) return json({ error: "Le moteur IA n’a pas retourné de résultat exploitable." }, 502);
  try {
    const analysis = JSON.parse(output);
    const reference = String(market.reference || "").trim();
    if (reference) {
      if (!String(analysis.buyer_email_subject || "").includes(reference)) {
        analysis.buyer_email_subject = "Consultation " + reference + " – Demande de précisions";
      }
      if (!String(analysis.buyer_email_body || "").includes(reference)) {
        analysis.buyer_email_body = "Référence du marché : " + reference + "\\n\\n" + String(analysis.buyer_email_body || "");
      }
    }
    return json({ analysis });
  } catch { return json({ error: "La réponse IA n’a pas respecté le format attendu." }, 502); }
});
