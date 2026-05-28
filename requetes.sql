-- ============================================================
-- PROJET ALSI61 — L'École des Mille et Une Danses
-- Fichier : requetes.sql
-- Les 15 requêtes SQL
-- ============================================================

USE ecole_danse;

-- ============================================================
-- PARTIE 7.1 — Requêtes de base (SELECT, WHERE, ORDER BY)
-- ============================================================

-- R1 : Liste de toutes les élèves triées par ordre alphabétique
-- On affiche toutes les élèves de l'école triées par nom puis prénom
SELECT 
    id_eleve,
    nom,
    prenom,
    date_naissance,
    email,
    niveau
FROM Eleve
ORDER BY nom ASC, prenom ASC;

-- ------------------------------------------------------------

-- R2 : Élèves de niveau intermédiaire ou avancé
-- On filtre sur un critère catégoriel : seules les élèves
-- ayant dépassé le niveau débutant sont affichées
SELECT 
    id_eleve,
    nom,
    prenom,
    niveau,
    date_inscription
FROM Eleve
WHERE niveau IN ('intermediaire', 'avance')
ORDER BY niveau, nom;

-- ------------------------------------------------------------

-- R3 : Tous les cours associés à un style donné (ex : id_style = 1)
-- On récupère tous les cours qui enseignent un style spécifique,
-- en joignant avec le nom du style pour plus de lisibilité
SELECT 
    c.id_cours,
    c.nom_cours,
    c.horaire,
    c.duree,
    c.capacite_max,
    s.nom_style
FROM Cours c
JOIN Style s ON c.id_style = s.id_style
WHERE c.id_style = 1
ORDER BY c.horaire;

-- ============================================================
-- PARTIE 7.2 — Requêtes avec jointures
-- ============================================================

-- R4 : Informations combinées des inscriptions avec le nom de l'élève et du cours (INNER JOIN)
-- On joint Inscription, Eleve et Cours pour obtenir
-- une vue complète de qui est inscrit à quel cours
SELECT 
    e.nom,
    e.prenom,
    e.niveau,
    c.nom_cours,
    c.horaire,
    i.date_inscription,
    i.statut
FROM Inscription i
INNER JOIN Eleve e  ON i.id_eleve = e.id_eleve
INNER JOIN Cours c  ON i.id_cours  = c.id_cours
ORDER BY e.nom, c.nom_cours;

-- ------------------------------------------------------------

-- R5 : Tous les cours, même ceux sans inscription (LEFT JOIN)
-- On liste tous les cours existants. Ceux qui n'ont aucune
-- inscription auront NULL dans les colonnes élève
SELECT 
    c.id_cours,
    c.nom_cours,
    c.horaire,
    COUNT(i.id_inscription) AS nb_inscrits
FROM Cours c
LEFT JOIN Inscription i ON c.id_cours = i.id_cours
GROUP BY c.id_cours, c.nom_cours, c.horaire
ORDER BY nb_inscrits DESC;

-- ------------------------------------------------------------

-- R6 : Nombre total d'inscriptions actives par style, avec le nom du style
-- On agrège les inscriptions en remontant jusqu'au style via le cours,
-- pour connaître la popularité de chaque style
SELECT 
    s.nom_style,
    s.origine,
    COUNT(i.id_inscription) AS total_inscriptions
FROM Style s
JOIN Cours c        ON s.id_style  = c.id_style
JOIN Inscription i  ON c.id_cours  = i.id_cours
WHERE i.statut = 'active'
GROUP BY s.id_style, s.nom_style, s.origine
ORDER BY total_inscriptions DESC;

-- ============================================================
-- PARTIE 7.3 — Requêtes avec agrégats (GROUP BY, HAVING)
-- ============================================================

-- R7 : Nombre d'élèves par niveau, trié par ordre décroissant
-- On groupe les élèves selon leur niveau et on compte
SELECT 
    niveau,
    COUNT(*) AS nb_eleves
FROM Eleve
GROUP BY niveau
ORDER BY nb_eleves DESC;

-- ------------------------------------------------------------

-- R8 : Professeurs ayant dispensé plus de 2 cours
-- On filtre avec HAVING les professeurs très actifs
SELECT 
    p.nom,
    p.prenom,
    p.specialite,
    COUNT(c.id_cours) AS nb_cours
FROM Professeur p
JOIN Cours c ON p.id_professeur = c.id_professeur
GROUP BY p.id_professeur, p.nom, p.prenom, p.specialite
HAVING COUNT(c.id_cours) > 2
ORDER BY nb_cours DESC;

-- ------------------------------------------------------------

-- R9 : Moyenne de la durée des cours par style, pour les styles
-- dont la durée moyenne dépasse 85 minutes
-- HAVING filtre après l'agrégation
SELECT 
    s.nom_style,
    AVG(c.duree)        AS duree_moyenne,
    COUNT(c.id_cours)   AS nb_cours
FROM Style s
JOIN Cours c ON s.id_style = c.id_style
GROUP BY s.id_style, s.nom_style
HAVING AVG(c.duree) > 85
ORDER BY duree_moyenne DESC;

-- ------------------------------------------------------------

-- R10 : Capacité maximale et minimale des cours par professeur
-- On cherche les extrêmes de capacité pour chaque professeur
SELECT 
    p.nom,
    p.prenom,
    MAX(c.capacite_max) AS capacite_max,
    MIN(c.capacite_max) AS capacite_min
FROM Professeur p
JOIN Cours c ON p.id_professeur = c.id_professeur
GROUP BY p.id_professeur, p.nom, p.prenom
ORDER BY p.nom;

-- ============================================================
-- PARTIE 7.4 — Requêtes avancées
-- ============================================================

-- R11 : Élèves inscrites à plus de cours que la moyenne globale (sous-requête scalaire)
-- La sous-requête calcule le nombre moyen d'inscriptions par élève,
-- la requête principale filtre celles qui dépassent cette moyenne
SELECT 
    e.nom,
    e.prenom,
    e.niveau,
    COUNT(i.id_inscription) AS nb_inscriptions
FROM Eleve e
JOIN Inscription i ON e.id_eleve = i.id_eleve
GROUP BY e.id_eleve, e.nom, e.prenom, e.niveau
HAVING COUNT(i.id_inscription) > (
    SELECT AVG(nb)
    FROM (
        SELECT COUNT(*) AS nb
        FROM Inscription
        GROUP BY id_eleve
    ) AS sous_requete
)
ORDER BY nb_inscriptions DESC;

-- ------------------------------------------------------------

-- R12 : Élèves qui ont TOUTES leurs inscriptions avec le statut 'active'
-- (NOT EXISTS : aucune de leurs inscriptions n'est inactive)
-- On utilise NOT EXISTS pour vérifier qu'il n'existe aucune
-- inscription non-active pour ces élèves
SELECT 
    e.nom,
    e.prenom,
    e.niveau
FROM Eleve e
WHERE EXISTS (
    SELECT 1 FROM Inscription i
    WHERE i.id_eleve = e.id_eleve
)
AND NOT EXISTS (
    SELECT 1 FROM Inscription i
    WHERE i.id_eleve = e.id_eleve
    AND i.statut != 'active'
)
ORDER BY e.nom;

-- ------------------------------------------------------------

-- R13 : Classement des élèves par nombre de participations aux compétitions,
-- avec départage par niveau (ORDER BY multi-colonnes + RANK)
SELECT 
    e.nom,
    e.prenom,
    e.niveau,
    COUNT(p.id_competition)             AS nb_participations,
    RANK() OVER (
        ORDER BY COUNT(p.id_competition) DESC, e.niveau DESC
    )                                   AS classement
FROM Eleve e
LEFT JOIN Participe p ON e.id_eleve = p.id_eleve
GROUP BY e.id_eleve, e.nom, e.prenom, e.niveau
ORDER BY classement;

-- ------------------------------------------------------------

-- R14 : Élèves ayant participé à des compétitions dans au moins 2 styles différents
-- La sous-requête avec COUNT DISTINCT vérifie la diversité des styles
SELECT 
    e.nom,
    e.prenom,
    e.niveau,
    COUNT(DISTINCT p.id_style) AS nb_styles_differents
FROM Eleve e
JOIN Participe p ON e.id_eleve = p.id_eleve
GROUP BY e.id_eleve, e.nom, e.prenom, e.niveau
HAVING COUNT(DISTINCT p.id_style) >= 2
ORDER BY nb_styles_differents DESC;

-- ------------------------------------------------------------

-- R15 : Pour chaque compétition, l'élève ayant obtenu le meilleur classement
-- En cas d'égalité, toutes les élèves à égalité sont affichées
-- On utilise une sous-requête corrélée pour trouver le min du classement
SELECT 
    co.nom_competition,
    e.nom,
    e.prenom,
    p.classement,
    p.resultat,
    s.nom_style
FROM Participe p
JOIN Eleve      e  ON p.id_eleve       = e.id_eleve
JOIN Competition co ON p.id_competition = co.id_competition
JOIN Style      s  ON p.id_style        = s.id_style
WHERE p.classement = (
    SELECT MIN(p2.classement)
    FROM Participe p2
    WHERE p2.id_competition = p.id_competition
)
ORDER BY co.nom_competition, p.classement;
