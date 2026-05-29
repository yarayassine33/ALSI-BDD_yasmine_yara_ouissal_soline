============================================================
PROJET ALSI61 — Bases de données
L'École des Mille et Une Danses
INGE1-APP-BDML — EFREI Paris 2025/2026
============================================================

Groupe : yara — ouissal — yasmine — soline
Enseignante : Lydia Khelifa Chibout
Date de rendu : 31 mai 2026

------------------------------------------------------------
DOMAINE CHOISI
------------------------------------------------------------
Gestion d'une école de danse orientale parisienne.
L'École des Mille et Une Danses est située dans le 11ème
arrondissement de Paris. Elle propose des cours de danse
orientale (égyptienne classique, tribal fusion, folklores
du Moyen-Orient et du Maghreb).

------------------------------------------------------------
CONTENU DU RÉPERTOIRE
------------------------------------------------------------
Livrable.pdf        — Rapport complet (description du domaine,
                      règles métier, dictionnaire des données,
                      MCD, MLD)
script_creation.sql — Script DDL + DML (création des tables
                      et insertion des données)
requetes.sql        — Les 15 requêtes SQL
src/app.py          — Application console Python
README.txt          — Ce fichier

------------------------------------------------------------
RÈGLES MÉTIER PRINCIPALES
------------------------------------------------------------
- Une élève ne peut pas s'inscrire deux fois au même cours
- Une élève doit avoir au moins 16 ans pour s'inscrire
- Un cours ne peut pas dépasser 15 élèves
- Un cours est dispensé par un seul professeur
- Un professeur ne peut pas donner plus de 20h par semaine
- Une élève ne peut participer à une compétition que si elle
  est au niveau intermédiaire ou avancé
- Deux cours ne peuvent pas occuper la même salle au même
  créneau horaire

------------------------------------------------------------
DICTIONNAIRE DES DONNÉES (résumé)
------------------------------------------------------------
Eleve         : id_eleve, nom, prenom, date_naissance,
                email, telephone, date_inscription, niveau
Professeur    : id_professeur, nom, prenom, email,
                telephone, specialite, date_embauche,
                heures_semaine
Salle         : id_salle, nom_salle, capacite,
                type_pratique, superficie
Style         : id_style, nom_style, origine,
                description, niveau_requis
Cours         : id_cours, nom_cours, horaire, duree,
                capacite_max, #id_professeur,
                #id_salle, #id_style
Inscription   : id_inscription, date_inscription,
                statut, #id_eleve, #id_cours
Competition   : id_competition, nom_competition,
                date_competition, lieu, niveau_requis
Participe     : #id_eleve, #id_competition, #id_style,
                resultat, classement (association ternaire)
Enseigne      : #id_professeur, #id_style

------------------------------------------------------------
INSTRUCTIONS DE LANCEMENT — BASE DE DONNÉES
------------------------------------------------------------
Prérequis : MySQL installé (version 8.0 ou supérieure)

1. Ouvrir MySQL Workbench
2. Ouvrir le fichier script_creation.sql
3. Exécuter le script complet (Ctrl+Maj+Entrée)
4. La base de données ecole_danse est créée automatiquement
5. Ouvrir requetes.sql pour exécuter les 15 requêtes

------------------------------------------------------------
INSTRUCTIONS DE LANCEMENT — APPLICATION PYTHON
------------------------------------------------------------
Prérequis :
  - Python 3.x installé
  - mysql-connector-python installé
    (pip install mysql-connector-python)
  - La base de données ecole_danse doit être créée
    au préalable (script_creation.sql)

Étapes :
1. Ouvrir src/app.py dans PyCharm ou un terminal
2. Modifier la ligne 12 : renseigner votre mot de passe MySQL
      password = "votre_mot_de_passe"
3. Lancer le fichier :
      python src/app.py
4. Le menu principal s'affiche dans le terminal

------------------------------------------------------------
FONCTIONNALITÉS DE L'APPLICATION
------------------------------------------------------------
1. Lister toutes les élèves
2. Ajouter une élève
3. Rechercher une élève par nom
4. Modifier le niveau d'une élève
5. Supprimer une élève
6. Afficher les statistiques par niveau
7. Rechercher par mot-clé
8. Afficher le détail d'une élève avec ses inscriptions

============================================================
