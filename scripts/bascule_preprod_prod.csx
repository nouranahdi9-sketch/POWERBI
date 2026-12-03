// Tabular Editor (C# Script) : bascule des sources du modèle Process Time Analyses_TEST.
// retour = false : preprod -> PROD ; retour = true : PROD -> preprod.
// Ouvrir le modèle dans Tabular Editor (dossier ...SemanticModel\definition, Power BI Desktop fermé),
// coller ce script dans l'onglet C# Script, l'exécuter (F5), puis enregistrer (Ctrl+S).

bool retour = false;

var serveurPreprod = "\"adb-5761093891575298.18.azuredatabricks.net\", \"sql/protocolv1/o/5761093891575298/0612-144800-uikjvj67\"";
var serveurProd    = "\"adb-6120597545375074.14.azuredatabricks.net\", \"/sql/1.0/warehouses/02983fe27612f7ca\"";
var catPreprod = "mal_maite_bi_preprd";
var catProd    = "mal_maite_bi_prd";

var deServeur   = retour ? serveurProd : serveurPreprod;
var versServeur = retour ? serveurPreprod : serveurProd;
var deCat       = retour ? catProd : catPreprod;
var versCat     = retour ? catPreprod : catProd;

int n = 0;
foreach (var p in Model.AllPartitions.OfType<MPartition>())
{
    if (p.Expression.Contains(deServeur))
    {
        p.Expression = p.Expression
            .Replace(deServeur, versServeur)
            .Replace("\"" + deCat + "\"", "\"" + versCat + "\"")
            .Replace(deCat + "_Database", versCat + "_Database");
        n++;
    }
}

int reste = Model.AllPartitions.OfType<MPartition>()
    .Count(p => p.Expression.Contains(deServeur) || p.Expression.Contains("\"" + deCat + "\""));

Info("Tables basculées : " + n + " (attendu : 32)\n"
   + "Références à l'ancien environnement restantes : " + reste + " (attendu : 0)\n\n"
   + "Penser à enregistrer (Ctrl+S).");
