-- ============================================================
-- PROJET ALSI61 — L'École des Mille et Une Danses
-- Script DDL + DML
-- SGBD : MySQL
-- ============================================================

-- ------------------------------------------------------------
-- 1. Création de la base de données
-- ------------------------------------------------------------
DROP DATABASE IF EXISTS ecole_danse;
CREATE DATABASE IF NOT EXISTS ecole_danse
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;
USE ecole_danse;

-- ------------------------------------------------------------
-- 2. Suppression des tables (ordre inverse des dépendances)
-- ------------------------------------------------------------
DROP TABLE IF EXISTS Participe;
DROP TABLE IF EXISTS Enseigne;
DROP TABLE IF EXISTS Inscription;
DROP TABLE IF EXISTS Cours;
DROP TABLE IF EXISTS Competition;
DROP TABLE IF EXISTS Style;
DROP TABLE IF EXISTS Salle;
DROP TABLE IF EXISTS Professeur;
DROP TABLE IF EXISTS Eleve;

-- ------------------------------------------------------------
-- 3. Création des tables
-- ------------------------------------------------------------

CREATE TABLE Eleve (
    id_eleve        INT             NOT NULL AUTO_INCREMENT,
    nom             VARCHAR(100)    NOT NULL,
    prenom          VARCHAR(100)    NOT NULL,
    date_naissance  DATE            NOT NULL,
    email           VARCHAR(150)    NOT NULL,
    telephone       VARCHAR(15)     NULL,
    date_inscription DATE           NOT NULL,
    niveau          ENUM('debutant','intermediaire','avance') NOT NULL DEFAULT 'debutant',
    CONSTRAINT pk_eleve       PRIMARY KEY (id_eleve),
    CONSTRAINT uq_eleve_email UNIQUE (email)
) ENGINE=InnoDB;

-- Note : la règle métier "âge minimum 16 ans" est vérifiée applicativement
-- MySQL n'autorise pas CURDATE() dans les contraintes CHECK

CREATE TABLE Professeur (
    id_professeur   INT             NOT NULL AUTO_INCREMENT,
    nom             VARCHAR(100)    NOT NULL,
    prenom          VARCHAR(100)    NOT NULL,
    email           VARCHAR(150)    NOT NULL,
    telephone       VARCHAR(15)     NULL,
    specialite      VARCHAR(100)    NOT NULL,
    date_embauche   DATE            NOT NULL,
    heures_semaine  DECIMAL(4,1)    NOT NULL DEFAULT 0.0,
    CONSTRAINT pk_professeur        PRIMARY KEY (id_professeur),
    CONSTRAINT uq_professeur_email  UNIQUE (email),
    CONSTRAINT chk_heures           CHECK (heures_semaine >= 0 AND heures_semaine <= 20)
) ENGINE=InnoDB;

CREATE TABLE Salle (
    id_salle        INT             NOT NULL AUTO_INCREMENT,
    nom_salle       VARCHAR(50)     NOT NULL,
    capacite        INT             NOT NULL,
    type_pratique   VARCHAR(100)    NOT NULL,
    superficie      DECIMAL(6,2)    NOT NULL,
    CONSTRAINT pk_salle         PRIMARY KEY (id_salle),
    CONSTRAINT uq_salle_nom     UNIQUE (nom_salle),
    CONSTRAINT chk_capacite     CHECK (capacite > 0),
    CONSTRAINT chk_superficie   CHECK (superficie > 0)
) ENGINE=InnoDB;

CREATE TABLE Style (
    id_style        INT             NOT NULL AUTO_INCREMENT,
    nom_style       VARCHAR(100)    NOT NULL,
    origine         VARCHAR(100)    NOT NULL,
    description     TEXT            NULL,
    niveau_requis   ENUM('debutant','intermediaire','avance') NOT NULL DEFAULT 'debutant',
    CONSTRAINT pk_style     PRIMARY KEY (id_style),
    CONSTRAINT uq_style_nom UNIQUE (nom_style)
) ENGINE=InnoDB;

CREATE TABLE Competition (
    id_competition      INT             NOT NULL AUTO_INCREMENT,
    nom_competition     VARCHAR(150)    NOT NULL,
    date_competition    DATE            NOT NULL,
    lieu                VARCHAR(200)    NOT NULL,
    niveau_requis       ENUM('intermediaire','avance') NOT NULL DEFAULT 'intermediaire',
    description         TEXT            NULL,
    CONSTRAINT pk_competition PRIMARY KEY (id_competition)
) ENGINE=InnoDB;

CREATE TABLE Cours (
    id_cours        INT             NOT NULL AUTO_INCREMENT,
    nom_cours       VARCHAR(150)    NOT NULL,
    horaire         DATETIME        NOT NULL,
    duree           INT             NOT NULL,
    capacite_max    INT             NOT NULL DEFAULT 15,
    id_professeur   INT             NOT NULL,
    id_salle        INT             NOT NULL,
    id_style        INT             NOT NULL,
    CONSTRAINT pk_cours         PRIMARY KEY (id_cours),
    CONSTRAINT chk_duree        CHECK (duree > 0),
    CONSTRAINT chk_capacite_max CHECK (capacite_max > 0 AND capacite_max <= 15),
    CONSTRAINT fk_cours_prof    FOREIGN KEY (id_professeur)
        REFERENCES Professeur(id_professeur)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_cours_salle   FOREIGN KEY (id_salle)
        REFERENCES Salle(id_salle)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_cours_style   FOREIGN KEY (id_style)
        REFERENCES Style(id_style)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Inscription (
    id_inscription  INT             NOT NULL AUTO_INCREMENT,
    id_eleve        INT             NOT NULL,
    id_cours        INT             NOT NULL,
    date_inscription DATE           NOT NULL,
    statut          ENUM('active','annulee','en_attente') NOT NULL DEFAULT 'active',
    CONSTRAINT pk_inscription       PRIMARY KEY (id_inscription),
    CONSTRAINT uq_inscription       UNIQUE (id_eleve, id_cours),
    CONSTRAINT fk_inscr_eleve       FOREIGN KEY (id_eleve)
        REFERENCES Eleve(id_eleve)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_inscr_cours       FOREIGN KEY (id_cours)
        REFERENCES Cours(id_cours)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Enseigne (
    id_professeur   INT NOT NULL,
    id_style        INT NOT NULL,
    CONSTRAINT pk_enseigne      PRIMARY KEY (id_professeur, id_style),
    CONSTRAINT fk_ens_prof      FOREIGN KEY (id_professeur)
        REFERENCES Professeur(id_professeur)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_ens_style     FOREIGN KEY (id_style)
        REFERENCES Style(id_style)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Participe (
    id_eleve        INT             NOT NULL,
    id_competition  INT             NOT NULL,
    id_style        INT             NOT NULL,
    resultat        VARCHAR(100)    NULL,
    classement      INT             NULL,
    CONSTRAINT pk_participe     PRIMARY KEY (id_eleve, id_competition, id_style),
    CONSTRAINT chk_classement   CHECK (classement IS NULL OR classement > 0),
    CONSTRAINT fk_part_eleve    FOREIGN KEY (id_eleve)
        REFERENCES Eleve(id_eleve)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_part_comp     FOREIGN KEY (id_competition)
        REFERENCES Competition(id_competition)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_part_style    FOREIGN KEY (id_style)
        REFERENCES Style(id_style)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- 4. Insertion des données (DML)
-- ============================================================

-- ------------------------------------------------------------
-- Styles de danse
-- ------------------------------------------------------------
INSERT INTO Style (nom_style, origine, description, niveau_requis) VALUES
('Danse egyptienne classique',   'Egypte',       'Style elegant issu du folklore egyptien, ondulations et expressivite', 'debutant'),
('Tribal Fusion',                'Etats-Unis',   'Fusion entre tribal americain et danse orientale moderne',            'intermediaire'),
('Folklores maghrebins',         'Maghreb',       'Danses traditionnelles du Maroc, Algerie et Tunisie',                'debutant'),
('Danse du sabre',               'Egypte',       'Style spectaculaire avec accessoire, requiert equilibre et technique', 'avance'),
('Baladi',                       'Egypte',       'Danse populaire egyptienne, style naturel et authentique',            'debutant'),
('Khaleeji',                     'Golfe Persique','Danse des pays du Golfe, caracterisee par les mouvements de cheveux', 'intermediaire');

-- ------------------------------------------------------------
-- Salles
-- ------------------------------------------------------------
INSERT INTO Salle (nom_salle, capacite, type_pratique, superficie) VALUES
('Salle Scheherazade',  15, 'Danse orientale classique',  45.00),
('Salle Nefertiti',     12, 'Tribal Fusion',              38.50),
('Salle Al-Andalus',    15, 'Folklores',                  50.00),
('Salle Jasmine',       10, 'Cours prives et avances',    30.00),
('Salle Shams',         15, 'Polyvalente',                55.00);

-- ------------------------------------------------------------
-- Professeurs
-- ------------------------------------------------------------
INSERT INTO Professeur (nom, prenom, email, telephone, specialite, date_embauche, heures_semaine) VALUES
('Mansouri',    'Leila',    'leila.mansouri@milledanses.fr',    '0612345678', 'Danse egyptienne classique', '2010-09-01', 18.0),
('Benhaddou',   'Samira',   'samira.benhaddou@milledanses.fr',  '0623456789', 'Tribal Fusion',              '2013-01-15', 15.0),
('Ferhat',      'Nadia',    'nadia.ferhat@milledanses.fr',      '0634567890', 'Folklores maghrebins',       '2015-03-01', 12.0),
('Khalil',      'Yasmine',  'yasmine.khalil@milledanses.fr',    '0645678901', 'Baladi',                     '2017-09-01', 10.0),
('Ouazzani',    'Rim',      'rim.ouazzani@milledanses.fr',      '0656789012', 'Khaleeji',                   '2019-01-10', 8.0),
('Benali',      'Hana',     'hana.benali@milledanses.fr',       '0667890123', 'Danse du sabre',             '2020-06-01', 6.0);

-- ------------------------------------------------------------
-- Enseigne (professeur x style)
-- ------------------------------------------------------------
INSERT INTO Enseigne (id_professeur, id_style) VALUES
(1, 1), (1, 5),
(2, 2), (2, 1),
(3, 3), (3, 6),
(4, 5), (4, 1),
(5, 6), (5, 3),
(6, 4), (6, 1);

-- ------------------------------------------------------------
-- Cours
-- ------------------------------------------------------------
INSERT INTO Cours (nom_cours, horaire, duree, capacite_max, id_professeur, id_salle, id_style) VALUES
('Egyptienne debutant lundi',       '2025-09-01 10:00:00', 90, 15, 1, 1, 1),
('Egyptienne intermediaire lundi',  '2025-09-01 12:00:00', 90, 12, 1, 1, 1),
('Tribal Fusion debutant mardi',    '2025-09-02 10:00:00', 90, 12, 2, 2, 2),
('Tribal Fusion avance jeudi',      '2025-09-04 18:00:00', 90, 10, 2, 4, 2),
('Folklores mercredi',              '2025-09-03 10:00:00', 90, 15, 3, 3, 3),
('Baladi debutant vendredi',        '2025-09-05 10:00:00', 90, 15, 4, 5, 5),
('Baladi intermediaire samedi',     '2025-09-06 10:00:00', 90, 12, 4, 1, 5),
('Khaleeji debutant samedi',        '2025-09-06 12:00:00', 90, 15, 5, 3, 6),
('Danse du sabre avance vendredi',  '2025-09-05 18:00:00', 90, 10, 6, 4, 4),
('Egyptienne avance mercredi',      '2025-09-03 18:00:00', 90, 10, 1, 4, 1),
('Tribal Fusion intermediaire sam', '2025-09-06 14:00:00', 90, 12, 2, 2, 2),
('Folklores avance lundi',          '2025-09-01 18:00:00', 90, 10, 3, 3, 3);

-- ------------------------------------------------------------
-- Eleves
-- ------------------------------------------------------------
INSERT INTO Eleve (nom, prenom, date_naissance, email, telephone, date_inscription, niveau) VALUES
('Berrada',     'Sofia',    '2000-03-12', 'sofia.berrada@mail.com',       '0611111111', '2024-09-01', 'debutant'),
('Tahiri',      'Ines',     '1998-07-22', 'ines.tahiri@mail.com',         '0622222222', '2023-09-01', 'intermediaire'),
('Moussaoui',   'Lina',     '2001-11-05', 'lina.moussaoui@mail.com',      '0633333333', '2024-09-01', 'debutant'),
('Ziani',       'Amira',    '1995-04-18', 'amira.ziani@mail.com',         '0644444444', '2022-09-01', 'avance'),
('Lahlou',      'Dounia',   '2002-08-30', 'dounia.lahlou@mail.com',       '0655555555', '2024-09-01', 'debutant'),
('Benkirane',   'Sara',     '1999-01-14', 'sara.benkirane@mail.com',      '0666666666', '2023-09-01', 'intermediaire'),
('Chraibi',     'Malak',    '2003-05-25', 'malak.chraibi@mail.com',       '0677777777', '2024-09-01', 'debutant'),
('Alaoui',      'Nora',     '1997-09-08', 'nora.alaoui@mail.com',         '0688888888', '2022-09-01', 'avance'),
('Soussi',      'Hajar',    '2001-12-19', 'hajar.soussi@mail.com',        '0699999999', '2023-09-01', 'intermediaire'),
('Kadiri',      'Rania',    '2000-06-03', 'rania.kadiri@mail.com',        '0610101010', '2024-09-01', 'debutant'),
('Ouali',       'Meryem',   '1996-02-27', 'meryem.ouali@mail.com',        '0621212121', '2022-09-01', 'avance'),
('Filali',      'Kenza',    '2002-10-11', 'kenza.filali@mail.com',        '0632323232', '2024-09-01', 'debutant'),
('Bensouda',    'Houda',    '1998-03-16', 'houda.bensouda@mail.com',      '0643434343', '2023-09-01', 'intermediaire'),
('Tazi',        'Fatima',   '2003-07-21', 'fatima.tazi@mail.com',         '0654545454', '2024-09-01', 'debutant'),
('Rifai',       'Zineb',    '1994-11-30', 'zineb.rifai@mail.com',         '0665656565', '2021-09-01', 'avance');

-- ------------------------------------------------------------
-- Inscriptions
-- ------------------------------------------------------------
INSERT INTO Inscription (id_eleve, id_cours, date_inscription, statut) VALUES
(1,  1,  '2024-09-01', 'active'),
(2,  2,  '2023-09-01', 'active'),
(3,  1,  '2024-09-01', 'active'),
(4,  10, '2022-09-01', 'active'),
(5,  6,  '2024-09-01', 'active'),
(6,  7,  '2023-09-01', 'active'),
(7,  1,  '2024-09-01', 'active'),
(8,  9,  '2022-09-01', 'active'),
(9,  2,  '2023-09-01', 'active'),
(10, 6,  '2024-09-01', 'active'),
(11, 10, '2022-09-01', 'active'),
(12, 1,  '2024-09-01', 'active'),
(13, 3,  '2023-09-01', 'active'),
(14, 8,  '2024-09-01', 'active'),
(15, 4,  '2021-09-01', 'active'),
(1,  6,  '2024-09-02', 'active'),
(2,  11, '2023-09-02', 'active'),
(3,  8,  '2024-09-02', 'active'),
(4,  4,  '2022-09-02', 'active'),
(6,  2,  '2023-09-02', 'active'),
(8,  4,  '2022-09-02', 'active'),
(9,  11, '2023-09-02', 'active'),
(11, 4,  '2022-09-02', 'active'),
(13, 7,  '2023-09-02', 'active'),
(5,  8,  '2024-09-02', 'en_attente'),
(7,  6,  '2024-09-02', 'active'),
(10, 8,  '2024-09-02', 'annulee'),
(12, 6,  '2024-09-02', 'active');

-- ------------------------------------------------------------
-- Competitions
-- ------------------------------------------------------------
INSERT INTO Competition (nom_competition, date_competition, lieu, niveau_requis, description) VALUES
('Festival Oriental Paris 2024',    '2024-11-15', 'Maison des Arts, Paris 11',     'intermediaire', 'Competition annuelle de danse orientale'),
('Championnat Tribal France 2024',  '2024-10-20', 'Theatre Mogador, Paris 9',      'avance',        'Championnat national de Tribal Fusion'),
('Nuits du Bosphore 2025',          '2025-03-08', 'Salle Gaveau, Paris 8',         'intermediaire', 'Spectacle-competition danse du monde'),
('Trophee Scheherazade 2025',       '2025-05-24', 'Centre Mandapa, Paris 13',      'avance',        'Trophee interne de l ecole'),
('Orientalys 2025',                 '2025-06-14', 'Grande Halle de la Villette',   'intermediaire', 'Grand festival de danse orientale de Paris');

-- ------------------------------------------------------------
-- Participations (ternaire : eleve x competition x style)
-- ------------------------------------------------------------
INSERT INTO Participe (id_eleve, id_competition, id_style, resultat, classement) VALUES
(4,  1, 1, '1er prix',          1),
(8,  1, 2, '2eme prix',         2),
(11, 1, 5, '3eme prix',         3),
(15, 1, 3, 'Mention speciale',  4),
(4,  2, 4, '1er prix',          1),
(8,  2, 2, '2eme prix',         2),
(11, 2, 2, '3eme prix',         3),
(15, 2, 4, NULL,                4),
(2,  3, 1, '2eme prix',         2),
(6,  3, 5, '3eme prix',         3),
(9,  3, 6, 'Mention',           4),
(13, 3, 3, NULL,                5),
(4,  4, 1, '1er prix',          1),
(8,  4, 2, '2eme prix',         2),
(15, 5, 3, '1er prix',          1),
(11, 5, 5, '2eme prix',         2),
(4,  5, 1, '3eme prix',         3);
