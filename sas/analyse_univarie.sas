/* Analyse univariée - SAS */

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

/* Vérification de structure */
proc contents data=bdd; run;

/* Vérification des valeurs manquantes */
proc means data=bdd n nmiss; var y_concrete_compresive; run;

/* Distribution de la variable cible */
proc univariate data=bdd;
    var y_concrete_compresive;
    histogram y_concrete_compresive / normal;
    inset mean median std / position=ne;
    title "Distribution de la variable à expliquer : Résistance du Béton";
run;

/* Histogrammes des variables explicatives */
%macro histo(var=);
    proc sgplot data=bdd;
        histogram &var;
        title "Distribution de la variable &var";
    run;
%mend;

%histo(var=cement);
%histo(var=blast_furnace);
%histo(var=fly_ash);
%histo(var=water);
%histo(var=super_plast);
%histo(var=coarse);
%histo(var=fine_aggr);
%histo(var=age);
%histo(var=y_concrete_compresive);

