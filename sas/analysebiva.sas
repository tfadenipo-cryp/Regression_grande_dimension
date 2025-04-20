/* Analyse bivariée - SAS */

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

/* Analyse graphique : nuages de points */
%macro scatter(var=);
    proc sgplot data=bdd;
        scatter x=&var y=y_concrete_compresive;
        title "Lien entre &var et la résistance à la compression du béton";
    run;
%mend;

%scatter(var=cement);
%scatter(var=blast_furnace);
%scatter(var=fly_ash);
%scatter(var=water);
%scatter(var=super_plast);
%scatter(var=coarse);
%scatter(var=fine_aggr);
%scatter(var=age);

/* Calculs des coefficients de corrélation de Pearson */
proc corr data=bdd;
    var cement blast_furnace fly_ash water super_plast coarse fine_aggr age;
    with y_concrete_compresive;
    title "Corrélations de Pearson avec la variable cible";
run;

/* Matrice de corrélation complète entre toutes les variables explicatives */
proc corr data=bdd plots(maxpoints=none)=matrix(histogram);
    var cement blast_furnace fly_ash water super_plast coarse fine_aggr age;
    title "Matrice de corrélation entre variables explicatives";
run;

