/* === Importation et préparation des données === */

%let path = /home/&sysuserid/projet;

proc import datafile="&path./Concrete_Data.xls"
    out=bdd
    dbms=xls
    replace;
    sheet="Sheet1";
    getnames=yes;
run;

/* Renommage des variables pour simplifier leur utilisation */
data bdd;
    set bdd;
    rename
        'Cement (component 1)(kg in a m^3'n = cement
        'Blast Furnace Slag (component 2)'n = blast_furnace
        'Fly Ash (component 3)(kg in a m^'n = fly_ash
        'Water  (component 4)(kg in a m^3'n = water
        'Superplasticizer (component 5)(k'n = super_plast
        'Coarse Aggregate  (component 6)('n = coarse
        'Fine Aggregate (component 7)(kg 'n = fine_aggr
        'Age (day)'n = age
        'Concrete compressive strength(MP'n = y_concrete_compresive;
run;

/* === Filtrage des valeurs extrêmes (méthode IQR) === */

/* Superplasticizer */
proc univariate data=bdd noprint;
    var super_plast;
    output out=iqr_sp pctlpts=25 75 pctlpre=Q;
run;

data _null_;
    set iqr_sp;
    call symputx('seuil_sup_sp', Q75 + 1.5*(Q75 - Q25));
run;

data bdd_ing;
    set bdd;
    if super_plast <= &seuil_sup_sp;
run;

/* Age */
proc univariate data=bdd_ing noprint;
    var age;
    output out=iqr_age pctlpts=25 75 pctlpre=Q;
run;

data _null_;
    set iqr_age;
    call symputx('seuil_sup_age', Q75 + 1.5*(Q75 - Q25));
run;

data bdd_ing;
    set bdd_ing;
    if age <= &seuil_sup_age;
run;

/* Vérification des variables de la base finale */
proc contents data=bdd_ing; run;

/* === Régression linéaire multiple === */

proc reg data=bdd_ing;
    model y_concrete_compresive = cement blast_furnace fly_ash water super_plast coarse fine_aggr age;
    title "Modèle de régression linéaire multiple - Complet (bdd_ing)";
run;
quit;

/*
Interprétation :
- Le modèle est globalement très significatif (p < 0.0001).
- R² ajusté ≈ 0.7584 → environ 76 % de la variance expliquée.
- Les variables cement, blast_furnace, fly_ash, water, super_plast et age sont très significatives (p < 0.05).
- coarse est proche du seuil (p ≈ 0.0726), potentiellement significative à 10 %.
- fine_aggr est non significative (p > 0.1).
*/

/* === Test de Durbin-Watson (autocorrélation des résidus) === */

proc reg data=bdd_ing;
    model y_concrete_compresive = cement blast_furnace fly_ash water super_plast coarse fine_aggr age / dw;
    title "Test de Durbin-Watson pour l'autocorrélation des erreurs";
run;
quit;

/*
Interprétation :
- Durbin-Watson = 1.235, ce qui est nettement inférieur à 2.
- Cela indique une autocorrélation positive des erreurs.
- L’autocorrélation de 1er ordre est de 0.378 → confirmant ce résultat.
*/

/* === Visualisation de l'autocorrélation dans les résidus === */

proc autoreg data=bdd_ing;
    model y_concrete_compresive = cement blast_furnace fly_ash water super_plast coarse fine_aggr age;
    output out=autocor_res r=resid;
run;

data autocor_res;
    set autocor_res;
    obs + 1;
run;

proc sgplot data=autocor_res;
    series x=obs y=resid;
    title "Autocorrélation des erreurs ";
run;

/* === ACF (fonction d'autocorrélation) des résidus === */

proc arima data=autocor_res;
    identify var=resid nlag=30;
    title "ACF des résidus - équivalent R acf()";
run;


/* === Test de Breusch-Pagan (hétéroscédasticité) === */

proc reg data=bdd_ing;
    model y_concrete_compresive = cement blast_furnace fly_ash water super_plast coarse fine_aggr age / white;
    title "Test de Breusch-Pagan pour l'homoscédasticité";
run;
quit;

/*
Interprétation :
- La correction de White est utilisée pour prendre en compte une éventuelle hétéroscédasticité.
- Les p-values corrigées restent très proches de celles non corrigées, et les variables significatives le restent.
- Cela suggère que l’hypothèse d’homoscédasticité (H0) peut être remise en question.
- L’ensemble indique la présence probable d’hétéroscédasticité, autrement dit : une dépendance entre la variance des erreurs et les variables explicatives.
*/



/* === Test de normalité des résidus === */

proc univariate data=autocor_res normal;
    var resid;
    title "Test de Shapiro-Wilk pour la normalité des résidus";
run;

/*
Interprétation :
- Le test de Shapiro-Wilk renvoie une p-value significativement inférieure à 5 %.
- Cela conduit à rejeter l'hypothèse nulle de normalité des erreurs.
- On conclut que les erreurs ne suivent pas une distribution normale.
- Cette non-normalité des résidus peut affecter certains tests statistiques classiques.
*/
proc glmselect data=bdd_ing;
    model y_concrete_compresive = cement blast_furnace fly_ash water super_plast coarse fine_aggr age /
        selection=stepwise(select=aic choose=aic);  /* Remplace par choose=bic pour le BIC */
    title "Sélection du meilleur modèle via AIC";
run;
proc glmselect data=bdd_ing plots=all;
    model y_concrete_compresive = cement blast_furnace fly_ash water super_plast coarse fine_aggr age /
        selection=stepwise(select=bic choose=bic) 
        stats=all;
    title "Sélection du meilleur modèle - Critère BIC";
run;
proc glmselect data=bdd_ing plots=all;
    model y_concrete_compresive = cement blast_furnace fly_ash water super_plast coarse fine_aggr age /
        selection=stepwise(select=sl) 
        sle=0.05 sls=0.05
        stats=all;
    title "Sélection du meilleur modèle - Critère de Fisher (test F)";
run;
