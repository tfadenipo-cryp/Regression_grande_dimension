/* === Régression en grande dimension :Lasso === */

proc standard data=bdd_ing mean=0 std=1 out=bdd_std;
    var cement blast_furnace fly_ash water super_plast fine_aggr age;
run;

/* === Méthode Lasso : sélection de variables avec régularisation === */
proc glmselect data=bdd_std plots(stepaxis=number)=(criterionpanel);
    model y_concrete_compresive = cement blast_furnace fly_ash water super_plast fine_aggr age /
        selection=lasso(choose=cv stop=none)       /* Sélection Lasso avec critère de validation croisée */
        cvmethod=random(10);                       /* Validation croisée aléatoire à 10 partitions */
    title "Régression Lasso - Sélection automatique de variables";
run;

/*
Interprétation :
- Le modèle optimal est atteint à l'étape 7, où toutes les variables explicatives sont sélectionnées.
- Cela signifie qu’aucune variable n’est jugée superflue par la méthode Lasso : toutes contribuent à la prédiction.
- La valeur minimale du critère CV PRESS est 66312.788, ce qui, rapporté au nombre d'observations (961), donne une erreur moyenne ≈ 68.99.
- Cette erreur est très proche de celle obtenue avec la méthode Ridge (dans R), ce qui confirme la cohérence des deux approches.
- Le coefficient associé à chaque variable peut être interprété directement en tenant compte de leur contribution standardisée.
*/
