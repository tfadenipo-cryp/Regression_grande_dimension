/* Analyse en Composantes Principales (ACP) - SAS */

/* Définir un chemin dynamique adapté à chaque utilisateur */
%let path = /home/&sysuserid/projet;

/* Import des données */
proc import datafile="&path./Concrete_Data.xls"
    out=bdd
    dbms=xls
    replace;
    sheet="Sheet1";
    getnames=yes;
run;

/* Renommage des colonnes pour faciliter l’étude */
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

/* Standardisation des variables explicatives */
proc standard data=bdd mean=0 std=1 out=bdd_std;
    var cement blast_furnace fly_ash water super_plast coarse fine_aggr age;
run;

/* Analyse en composantes principales */
proc princomp data=bdd_std out=acp_scores plots=all;
    var cement blast_furnace fly_ash water super_plast coarse fine_aggr age;
    title "Analyse en Composantes Principales (ACP)";
run;

/* Projection des individus sur les deux premiers axes principaux */
proc sgplot data=acp_scores;
    scatter x=prin1 y=prin2;
    title "Projection des individus sur le plan (1,2)";
run;

/* Analyse des contributions des variables */
proc corr data=acp_scores noprob;
    var cement blast_furnace fly_ash water super_plast coarse fine_aggr age;
    with prin1 prin2;
    title "Corrélation des variables avec les axes principaux (ACP)";
run;
