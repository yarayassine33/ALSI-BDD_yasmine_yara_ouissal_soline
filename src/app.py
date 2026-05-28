# ============================================================
# PROJET ALSI61 — L'École des Mille et Une Danses
# Application console Python — Gestion des élèves
# ============================================================

import mysql.connector
from mysql.connector import Error

# ------------------------------------------------------------
# Connexion à la base de données
# ------------------------------------------------------------
def connexion():
    try:
        conn = mysql.connector.connect(
            host     = "localhost",
            user     = "root",
            password = "root",       
            database = "ecole_danse"
        )
        return conn
    except Error as e:
        print(f"\n[ERREUR] Connexion impossible : {e}")
        return None

# ------------------------------------------------------------
# Affichage du menu principal
# ------------------------------------------------------------
def afficher_menu():
    print("\n" + "="*50)
    print("   L'École des Mille et Une Danses — Menu")
    print("="*50)
    print("  1. Lister toutes les élèves")
    print("  2. Ajouter une élève")
    print("  3. Rechercher une élève par nom")
    print("  4. Modifier le niveau d'une élève")
    print("  5. Supprimer une élève")
    print("  6. Afficher les statistiques par niveau")
    print("  7. Rechercher par mot-clé (nom ou prénom)")
    print("  8. Afficher le détail d'une élève")
    print("  0. Quitter")
    print("="*50)

# ------------------------------------------------------------
# 1. Lister toutes les élèves
# ------------------------------------------------------------
def lister_eleves(conn):
    cursor = conn.cursor()
    cursor.execute("""
        SELECT id_eleve, nom, prenom, niveau, email, date_inscription
        FROM Eleve
        ORDER BY nom ASC, prenom ASC
    """)
    eleves = cursor.fetchall()
    print(f"\n{'ID':<5} {'Nom':<15} {'Prénom':<15} {'Niveau':<15} {'Email':<30} {'Inscription'}")
    print("-" * 90)
    for e in eleves:
        print(f"{e[0]:<5} {e[1]:<15} {e[2]:<15} {e[3]:<15} {e[4]:<30} {e[5]}")
    print(f"\n{len(eleves)} élève(s) trouvée(s).")
    cursor.close()

# ------------------------------------------------------------
# 2. Ajouter une élève
# ------------------------------------------------------------
def ajouter_eleve(conn):
    print("\n--- Ajouter une élève ---")
    nom             = input("Nom          : ").strip()
    prenom          = input("Prénom       : ").strip()
    date_naissance  = input("Date naissance (YYYY-MM-DD) : ").strip()
    email           = input("Email        : ").strip()
    telephone       = input("Téléphone    : ").strip()
    date_inscription = input("Date inscription (YYYY-MM-DD) : ").strip()
    print("Niveau : 1=debutant  2=intermediaire  3=avance")
    choix_niveau = input("Niveau (1/2/3) : ").strip()
    niveaux = {"1": "debutant", "2": "intermediaire", "3": "avance"}
    niveau = niveaux.get(choix_niveau, "debutant")

    try:
        cursor = conn.cursor()
        cursor.execute("""
            INSERT INTO Eleve (nom, prenom, date_naissance, email, telephone, date_inscription, niveau)
            VALUES (%s, %s, %s, %s, %s, %s, %s)
        """, (nom, prenom, date_naissance, email, telephone, date_inscription, niveau))
        conn.commit()
        print(f"\n[OK] Élève '{prenom} {nom}' ajoutée avec succès (ID : {cursor.lastrowid})")
        cursor.close()
    except Error as e:
        print(f"\n[ERREUR] {e}")

# ------------------------------------------------------------
# 3. Rechercher une élève par nom
# ------------------------------------------------------------
def rechercher_eleve(conn):
    print("\n--- Rechercher par nom ---")
    nom = input("Nom à rechercher : ").strip()
    cursor = conn.cursor()
    cursor.execute("""
        SELECT id_eleve, nom, prenom, niveau, email, telephone
        FROM Eleve
        WHERE nom LIKE %s
        ORDER BY nom, prenom
    """, (f"%{nom}%",))
    resultats = cursor.fetchall()
    if resultats:
        print(f"\n{'ID':<5} {'Nom':<15} {'Prénom':<15} {'Niveau':<15} {'Email':<30} {'Téléphone'}")
        print("-" * 90)
        for r in resultats:
            print(f"{r[0]:<5} {r[1]:<15} {r[2]:<15} {r[3]:<15} {r[4]:<30} {r[5]}")
        print(f"\n{len(resultats)} résultat(s).")
    else:
        print("[INFO] Aucune élève trouvée.")
    cursor.close()

# ------------------------------------------------------------
# 4. Modifier le niveau d'une élève
# ------------------------------------------------------------
def modifier_eleve(conn):
    print("\n--- Modifier le niveau d'une élève ---")
    try:
        id_eleve = int(input("ID de l'élève : ").strip())
    except ValueError:
        print("[ERREUR] ID invalide.")
        return

    cursor = conn.cursor()
    cursor.execute("SELECT nom, prenom, niveau FROM Eleve WHERE id_eleve = %s", (id_eleve,))
    eleve = cursor.fetchone()
    if not eleve:
        print("[INFO] Élève introuvable.")
        cursor.close()
        return

    print(f"Élève : {eleve[1]} {eleve[0]} — Niveau actuel : {eleve[2]}")
    print("Nouveau niveau : 1=debutant  2=intermediaire  3=avance")
    choix = input("Choix (1/2/3) : ").strip()
    niveaux = {"1": "debutant", "2": "intermediaire", "3": "avance"}
    nouveau_niveau = niveaux.get(choix)
    if not nouveau_niveau:
        print("[ERREUR] Choix invalide.")
        cursor.close()
        return

    cursor.execute("""
        UPDATE Eleve SET niveau = %s WHERE id_eleve = %s
    """, (nouveau_niveau, id_eleve))
    conn.commit()
    print(f"\n[OK] Niveau mis à jour : {eleve[2]} → {nouveau_niveau}")
    cursor.close()

# ------------------------------------------------------------
# 5. Supprimer une élève
# ------------------------------------------------------------
def supprimer_eleve(conn):
    print("\n--- Supprimer une élève ---")
    try:
        id_eleve = int(input("ID de l'élève à supprimer : ").strip())
    except ValueError:
        print("[ERREUR] ID invalide.")
        return

    cursor = conn.cursor()
    cursor.execute("SELECT nom, prenom FROM Eleve WHERE id_eleve = %s", (id_eleve,))
    eleve = cursor.fetchone()
    if not eleve:
        print("[INFO] Élève introuvable.")
        cursor.close()
        return

    confirmation = input(f"Confirmer la suppression de {eleve[1]} {eleve[0]} ? (oui/non) : ").strip().lower()
    if confirmation == "oui":
        cursor.execute("DELETE FROM Eleve WHERE id_eleve = %s", (id_eleve,))
        conn.commit()
        print(f"\n[OK] Élève '{eleve[1]} {eleve[0]}' supprimée.")
    else:
        print("[INFO] Suppression annulée.")
    cursor.close()

# ------------------------------------------------------------
# 6. Statistiques par niveau
# ------------------------------------------------------------
def statistiques(conn):
    cursor = conn.cursor()
    cursor.execute("""
        SELECT niveau, COUNT(*) AS nb_eleves
        FROM Eleve
        GROUP BY niveau
        ORDER BY nb_eleves DESC
    """)
    stats = cursor.fetchall()
    print("\n--- Statistiques par niveau ---")
    print(f"\n{'Niveau':<20} {'Nombre d élèves'}")
    print("-" * 35)
    total = 0
    for s in stats:
        print(f"{s[0]:<20} {s[1]}")
        total += s[1]
    print("-" * 35)
    print(f"{'TOTAL':<20} {total}")
    cursor.close()

# ------------------------------------------------------------
# 7. Recherche par mot-clé (nom ou prénom)
# ------------------------------------------------------------
def recherche_mot_cle(conn):
    print("\n--- Recherche par mot-clé ---")
    mot = input("Mot-clé (nom ou prénom) : ").strip()
    cursor = conn.cursor()
    cursor.execute("""
        SELECT id_eleve, nom, prenom, niveau, email
        FROM Eleve
        WHERE nom LIKE %s OR prenom LIKE %s
        ORDER BY nom
    """, (f"%{mot}%", f"%{mot}%"))
    resultats = cursor.fetchall()
    if resultats:
        print(f"\n{'ID':<5} {'Nom':<15} {'Prénom':<15} {'Niveau':<15} {'Email'}")
        print("-" * 75)
        for r in resultats:
            print(f"{r[0]:<5} {r[1]:<15} {r[2]:<15} {r[3]:<15} {r[4]}")
        print(f"\n{len(resultats)} résultat(s).")
    else:
        print("[INFO] Aucun résultat.")
    cursor.close()

# ------------------------------------------------------------
# 8. Détail d'une élève avec ses inscriptions
# ------------------------------------------------------------
def detail_eleve(conn):
    print("\n--- Détail d'une élève ---")
    try:
        id_eleve = int(input("ID de l'élève : ").strip())
    except ValueError:
        print("[ERREUR] ID invalide.")
        return

    cursor = conn.cursor()
    cursor.execute("""
        SELECT nom, prenom, date_naissance, email, telephone, date_inscription, niveau
        FROM Eleve WHERE id_eleve = %s
    """, (id_eleve,))
    eleve = cursor.fetchone()
    if not eleve:
        print("[INFO] Élève introuvable.")
        cursor.close()
        return

    print(f"\n{'='*40}")
    print(f"  {eleve[1]} {eleve[0]}")
    print(f"{'='*40}")
    print(f"  Niveau          : {eleve[6]}")
    print(f"  Date naissance  : {eleve[2]}")
    print(f"  Email           : {eleve[3]}")
    print(f"  Téléphone       : {eleve[4]}")
    print(f"  Inscrite depuis : {eleve[5]}")

    cursor.execute("""
        SELECT c.nom_cours, s.nom_style, c.horaire, i.statut
        FROM Inscription i
        JOIN Cours c  ON i.id_cours  = c.id_cours
        JOIN Style s  ON c.id_style  = s.id_style
        WHERE i.id_eleve = %s
    """, (id_eleve,))
    inscriptions = cursor.fetchall()
    print(f"\n  Cours inscrits ({len(inscriptions)}) :")
    print(f"  {'-'*60}")
    if inscriptions:
        for ins in inscriptions:
            print(f"  - {ins[0]} | {ins[1]} | {ins[2]} | {ins[3]}")
    else:
        print("  Aucune inscription.")
    cursor.close()

# ------------------------------------------------------------
# Programme principal
# ------------------------------------------------------------
def main():
    print("\nConnexion à la base de données...")
    conn = connexion()
    if not conn:
        print("Impossible de démarrer l'application.")
        return

    print("[OK] Connecté à ecole_danse")

    while True:
        afficher_menu()
        choix = input("\nVotre choix : ").strip()

        if   choix == "1": lister_eleves(conn)
        elif choix == "2": ajouter_eleve(conn)
        elif choix == "3": rechercher_eleve(conn)
        elif choix == "4": modifier_eleve(conn)
        elif choix == "5": supprimer_eleve(conn)
        elif choix == "6": statistiques(conn)
        elif choix == "7": recherche_mot_cle(conn)
        elif choix == "8": detail_eleve(conn)
        elif choix == "0":
            print("\nAu revoir !\n")
            break
        else:
            print("[INFO] Choix invalide, réessayez.")

    conn.close()

if __name__ == "__main__":
    main()
