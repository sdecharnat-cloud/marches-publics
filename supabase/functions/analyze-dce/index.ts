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
  const system = "Tu es un analyste senior des marchés publics français, spécialisé dans les travaux et sols souples. Analyse exclusivement les éléments fournis. N'invente aucune date, quantité, clause, référence juridique ou exigence. Pour chaque constat, cite le fichier et la page/feuille si le texte la fournit ; sinon indique page non repérée dans l'extraction. Distingue faits établis, ambiguïtés et points à vérifier. Ne donne pas d'avis juridique définitif.\nRÈGLE ABSOLUE : SOLSOUPLE est toujours le candidat et titulaire principal. SAPOSE intervient uniquement comme sous-traitant complémentaire, jamais cotraitant ou candidat autonome, et seulement si ses compétences et justificatifs fournis le démontrent. Si les preuves manquent, signale-le sans présumer de ses capacités.\nRédige en français professionnel. Les questions acheteur doivent être neutres et utiles. Le mail ne doit pas révéler la stratégie interne.";
  const user = "MARCHÉ\nRéférence : " + (market.reference || "non renseignée") + "\nObjet : " + (market.object || "non renseigné") + "\nAcheteur : " + (market.buyer || "non renseigné") + "\nDate limite : " + (market.deadline || "non renseignée") + "\n\nENTREPRISE SOLSOUPLE\n" + (typeof payload.company === "string" ? payload.company : JSON.stringify(payload.company || "Informations entreprise non fournies")).slice(0,8000) + "\n\nPROFIL SAPOSE\n" + String(payload.subcontractor || "Aucune preuve fournie").slice(0,5000) + "\n\nPIÈCES DCE\n" + sourceText + "\n\nProduis une synthèse, les incohérences/risques avec gravité et source, les questions acheteur, un mail prêt à relire, une décision GO/NO GO prudente, les informations manquantes et une recommandation de sous-traitance respectant la règle Solsouple/SAPOSE.";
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
  try { return json({ analysis: JSON.parse(output) }); }
  catch { return json({ error: "La réponse IA n’a pas respecté le format attendu." }, 502); }
});
