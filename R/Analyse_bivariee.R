#Analyse bivariée ----


# Installer et charger le package corrplot ----
install.packages("readxl")
install.packages("corrplot")
install.packages("ggplot2")
install.packages("ggcorrplot")

library("readxl")
library("corrplot")
library("ggplot2")
library("rlang")
library("ggcorrplot")



# Charger les données ( Verifier si on se trouve bien dans le repertoire juste avant "Data") ----
bdd <- read_excel("Data/Concrete_Data.xls")

# Vérifier les premières lignes des données
head(bdd)

# Vérifier si toutes les colonnes sont numériques
str(bdd)
bdd_numeric <- bdd[, sapply(bdd, is.numeric)]



#Je change les noms des variables pour plus de lisibilité

bdd_change <- bdd_numeric
colnames(bdd_change) <- c("Cement", "Slag", "Fly_Ash", "Water", "Superplasticizer", 
                   "Coarse_Agg", "Fine_Agg", "Age", "Strength")

# Calcul de la matrice de corrélation 
cor_matrix <- cor(bdd_change, use = "complete.obs")
print(cor_matrix)


#Graphe de la matrice de corelation
ggcorrplot(cor_matrix, 
           hc.order = TRUE,        # Réorganise en clustering hiérarchique
           type = "upper",         # Affiche uniquement la moitié inférieure
           lab = TRUE,             # Ajout des valeurs de corrélation
           lab_size = 2.5,         # Réduit la taille du texte
           tl.cex = 8)             # Réduit la taille des variables




# Renommer les colonnes avec des noms valides
colnames(bdd) <- make.names(colnames(bdd))

# Mettre à jour la liste des variables
variables <- colnames(bdd)

# Boucle pour générer les graphiques
for (var in variables) {
  print(ggplot(bdd, aes_string(x = var)) + 
          geom_histogram(bins = 30, fill = "skyblue", color = "black", alpha = 0.7) + 
          labs(title = paste("Histogramme de", var), x = var, y = "Fréquence") + 
          theme_minimal())
  
  print(ggplot(bdd, aes_string(x = var)) + 
          geom_boxplot(fill = "lightgreen", color = "darkgreen", alpha = 0.7) + 
          labs(title = paste("Boxplot de", var), x = var, y = "") + 
          theme_minimal())
  
  print(ggplot(bdd, aes_string(x = var)) + 
          geom_density(fill = "lightcoral", color = "red", alpha = 0.6) + 
          labs(title = paste("Densité de", var), x = var, y = "Densité") + 
          theme_minimal())
}



#Avcec toutes ces données, on peut déterminer les variables en corélations 
#Ainsi que la répartitions en fréquence des variables 
#Et de ce fait déterminer les variables à catégoriser pour la suite de l'etude.

#Liste des variables fortement corélées entres elles(seuil : 0.5):

#Strength -- Cement
#Water -- Superplasticizer


#Liste des variables avec beaucoup de pique sur l'histogramme de fréquence

#Strength
#Fine.Aggretate
#Coarse.Aggretate
#Water
#Cement



