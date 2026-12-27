       IDENTIFICATION DIVISION.
       PROGRAM-ID. BANQUE.

       ENVIRONMENT DIVISION.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
       EXEC SQL INCLUDE SQLCA END-EXEC.
       EXEC SQL BEGIN DECLARE SECTION END-EXEC.
       01 WS-ID           PIC 9(9).
       01 WS-EMETTEUR     PIC 9(9).
       01 WS-BENEFICIAIRE PIC 9(9).
       01 WS-TITULAIRE    PIC X(50).
       01 WS-SOLDE-TEXTE  PIC X(20).
       01 WS-MONTANT      PIC S9(10)V99.
       01 WS-MONTANT-TEXTE PIC X(13).
       01 WS-PASSWORD     PIC X(128).
       EXEC SQL END DECLARE SECTION END-EXEC.
       01 WS-CONFIRMATION PIC X.
       01 WS-VIREMENT-OK  PIC X.
       01 WS-ETAPE        PIC X(20).
       01 WS-SQLCODE-ERREUR PIC S9(9) COMP-5.
       01 WS-IDENTIFIANT-ENTREE PIC X(64).
       01 WS-MONTANT-ENTREE PIC X(64).
       01 WS-ENTREE-VALIDE PIC X.
       01 WS-SAISIES-VALIDES PIC X.
       01 WS-ENTREE-LONGUEUR PIC 9(3) COMP-5.
       01 WS-POSITION PIC 9(3) COMP-5.
       01 WS-ID-CONVERTI PIC 9(9).
       01 WS-NB-CHIFFRES-ENTIER PIC 9(3) COMP-5.
       01 WS-NB-DECIMALES PIC 9(3) COMP-5.
       01 WS-DECIMAL-TROUVE PIC X.
       01 WS-MONTANT-AFFICHAGE PIC +9(10).99.
       01 WS-MONTANT-SQL-EDIT PIC 9(10).99.
       01 WS-NB-VIREMENTS PIC 9(5) VALUE 0.
       01 WS-FIN-HISTORIQUE PIC X VALUE "N".
       01 WS-CHOIX        PIC 9 VALUE 0.

      * Déclare le curseur qui parcourt les virements du plus récent au plus ancien.
       EXEC SQL
           DECLARE CUR_VIREMENT CURSOR FOR
               SELECT EMETTEUR, BENEFICIAIRE, CHAR(MONTANT, '.')
               FROM VIREMENT
               ORDER BY ID DESC
       END-EXEC.

       PROCEDURE DIVISION.
           PERFORM CONNECTER-DB2
           PERFORM MENU-PRINCIPAL
           EXEC SQL COMMIT END-EXEC
           EXEC SQL DISCONNECT ALL END-EXEC
           STOP RUN.

       CONNECTER-DB2.
           ACCEPT WS-PASSWORD FROM ENVIRONMENT "DB2_PASSWORD"
           EXEC SQL
               CONNECT TO 'odbc://BANQUE?autocommit=off'
               USER 'db2inst1' USING :WS-PASSWORD
           END-EXEC
           IF SQLCODE = 0
               DISPLAY "CONNEXION DB2 REUSSIE"
           ELSE
               DISPLAY "ERREUR DB2 : " SQLCODE
               STOP RUN
           END-IF.

       AFFICHER-MENU.
           DISPLAY X"1B" "[1;36m"
           DISPLAY "=============================="
           DISPLAY "     BANQUE - COBOL + DB2"
           DISPLAY "=============================="
           DISPLAY X"1B" "[0m"
           DISPLAY X"1B" "[1;33m" "1. Consulter un compte"
           DISPLAY X"1B" "[1;32m" "2. Effectuer un virement"
           DISPLAY X"1B" "[1;35m" "3. Historique des virements"
           DISPLAY X"1B" "[1;31m" "4. Quitter" X"1B" "[0m"
           DISPLAY X"1B" "[1;37m" "Choix : " WITH NO ADVANCING
           DISPLAY X"1B" "[0m" WITH NO ADVANCING
           ACCEPT WS-CHOIX.

       MENU-PRINCIPAL.
           PERFORM UNTIL WS-CHOIX = 4
               PERFORM AFFICHER-MENU
               EVALUATE WS-CHOIX
                   WHEN 1 PERFORM CONSULTER-COMPTE
                   WHEN 2 PERFORM EFFECTUER-VIREMENT
                   WHEN 3 PERFORM HISTORIQUE
                   WHEN 4 DISPLAY "AU REVOIR"
                   WHEN OTHER DISPLAY "CHOIX INVALIDE"
               END-EVALUATE
           END-PERFORM.

       CONSULTER-COMPTE.
           DISPLAY "NUMERO DE COMPTE : "
           ACCEPT WS-ID
           EXEC SQL
               SELECT TITULAIRE, CHAR(SOLDE, '.')
               INTO :WS-TITULAIRE, :WS-SOLDE-TEXTE
               FROM COMPTE WHERE ID = :WS-ID
           END-EXEC
           EVALUATE SQLCODE
               WHEN 0
                   DISPLAY X"1B" "[1;36m"
                           "CLIENT : " WS-TITULAIRE X"1B" "[0m"
                   DISPLAY X"1B" "[1;32m"
                           "SOLDE : "
                           FUNCTION TRIM(WS-SOLDE-TEXTE)
                           X"1B" "[0m"
               WHEN 100
                   DISPLAY "COMPTE INTROUVABLE"
               WHEN OTHER
                   DISPLAY "ERREUR SQL : " SQLCODE
           END-EVALUATE
           EXEC SQL COMMIT END-EXEC.

       EFFECTUER-VIREMENT.
           MOVE "O" TO WS-SAISIES-VALIDES
           DISPLAY "COMPTE EMETTEUR : "
           ACCEPT WS-IDENTIFIANT-ENTREE
           PERFORM VALIDER-IDENTIFIANT
           IF WS-ENTREE-VALIDE = "O"
               MOVE WS-ID-CONVERTI TO WS-EMETTEUR
           ELSE
               MOVE "N" TO WS-SAISIES-VALIDES
           END-IF
           DISPLAY "COMPTE BENEFICIAIRE : "
           ACCEPT WS-IDENTIFIANT-ENTREE
           PERFORM VALIDER-IDENTIFIANT
           IF WS-ENTREE-VALIDE = "O"
               MOVE WS-ID-CONVERTI TO WS-BENEFICIAIRE
           ELSE
               MOVE "N" TO WS-SAISIES-VALIDES
           END-IF
           DISPLAY "MONTANT : "
           ACCEPT WS-MONTANT-ENTREE
           PERFORM VALIDER-MONTANT
           IF WS-ENTREE-VALIDE NOT = "O"
               MOVE "N" TO WS-SAISIES-VALIDES
           END-IF
           IF WS-SAISIES-VALIDES = "O"
               AND WS-MONTANT > 0
               AND WS-EMETTEUR IS NOT EQUAL
               TO WS-BENEFICIAIRE
               MOVE WS-MONTANT TO WS-MONTANT-SQL-EDIT
               MOVE WS-MONTANT-SQL-EDIT TO WS-MONTANT-TEXTE
               DISPLAY "DONNEES VALIDES"
               DISPLAY "EMETTEUR : " WS-EMETTEUR
               DISPLAY "BENEFICIAIRE : " WS-BENEFICIAIRE
               MOVE WS-MONTANT TO WS-MONTANT-AFFICHAGE
               DISPLAY "MONTANT : " WS-MONTANT-AFFICHAGE
               DISPLAY "CONFIRMER LE VIREMENT ? (O/N) : "
               ACCEPT WS-CONFIRMATION
               IF WS-CONFIRMATION = "O"
                   MOVE "O" TO WS-VIREMENT-OK
                   PERFORM DEBITER-COMPTE
                   IF WS-VIREMENT-OK = "O"
                       PERFORM CREDITER-COMPTE
                   END-IF
                   IF WS-VIREMENT-OK = "O"
                       PERFORM ENREGISTRER-VIREMENT
                   END-IF
                   IF WS-VIREMENT-OK = "O"
                       EXEC SQL COMMIT END-EXEC
                       IF SQLCODE = 0
                           DISPLAY "VIREMENT EFFECTUE"
                           PERFORM AFFICHER-SOLDES
                       ELSE
                           MOVE SQLCODE TO WS-SQLCODE-ERREUR
                           MOVE "COMMIT" TO WS-ETAPE
                           PERFORM ANNULER-VIREMENT
                       END-IF
                   END-IF
               ELSE
                   DISPLAY "VIREMENT ANNULE"
               END-IF
           ELSE
               DISPLAY "MONTANT OU COMPTES INVALIDES"
           END-IF.

       VALIDER-IDENTIFIANT.
           MOVE "O" TO WS-ENTREE-VALIDE
           COMPUTE WS-ENTREE-LONGUEUR =
               FUNCTION LENGTH(FUNCTION TRIM(WS-IDENTIFIANT-ENTREE))
           IF WS-ENTREE-LONGUEUR < 1 OR WS-ENTREE-LONGUEUR > 9
               MOVE "N" TO WS-ENTREE-VALIDE
           ELSE
               MOVE FUNCTION TRIM(WS-IDENTIFIANT-ENTREE)
                   TO WS-IDENTIFIANT-ENTREE
               PERFORM VARYING WS-POSITION FROM 1 BY 1
                   UNTIL WS-POSITION > WS-ENTREE-LONGUEUR
                   IF WS-IDENTIFIANT-ENTREE(WS-POSITION:1)
                       IS NOT NUMERIC
                       MOVE "N" TO WS-ENTREE-VALIDE
                   END-IF
               END-PERFORM
               IF WS-ENTREE-VALIDE = "O"
                   COMPUTE WS-ID-CONVERTI =
                       FUNCTION NUMVAL(WS-IDENTIFIANT-ENTREE)
               END-IF
           END-IF.

       VALIDER-MONTANT.
           MOVE "O" TO WS-ENTREE-VALIDE
           MOVE "N" TO WS-DECIMAL-TROUVE
           MOVE 0 TO WS-NB-CHIFFRES-ENTIER
                     WS-NB-DECIMALES
           COMPUTE WS-ENTREE-LONGUEUR =
               FUNCTION LENGTH(FUNCTION TRIM(WS-MONTANT-ENTREE))
           IF WS-ENTREE-LONGUEUR < 1 OR WS-ENTREE-LONGUEUR > 13
               MOVE "N" TO WS-ENTREE-VALIDE
           ELSE
               MOVE FUNCTION TRIM(WS-MONTANT-ENTREE)
                   TO WS-MONTANT-ENTREE
               PERFORM VARYING WS-POSITION FROM 1 BY 1
                   UNTIL WS-POSITION > WS-ENTREE-LONGUEUR
                   EVALUATE TRUE
                       WHEN WS-MONTANT-ENTREE(WS-POSITION:1) = "."
                       WHEN WS-MONTANT-ENTREE(WS-POSITION:1) = ","
                           IF WS-DECIMAL-TROUVE = "O"
                               OR WS-NB-CHIFFRES-ENTIER = 0
                               OR WS-POSITION = WS-ENTREE-LONGUEUR
                               MOVE "N" TO WS-ENTREE-VALIDE
                           ELSE
                               MOVE "O" TO WS-DECIMAL-TROUVE
                           END-IF
                       WHEN WS-MONTANT-ENTREE(WS-POSITION:1)
                           IS NUMERIC
                           IF WS-DECIMAL-TROUVE = "O"
                               ADD 1 TO WS-NB-DECIMALES
                           ELSE
                               ADD 1 TO WS-NB-CHIFFRES-ENTIER
                           END-IF
                       WHEN OTHER
                           MOVE "N" TO WS-ENTREE-VALIDE
                   END-EVALUATE
                   IF WS-NB-CHIFFRES-ENTIER > 10
                       OR WS-NB-DECIMALES > 2
                       MOVE "N" TO WS-ENTREE-VALIDE
                   END-IF
               END-PERFORM
           END-IF
           IF WS-ENTREE-VALIDE = "O"
               INSPECT WS-MONTANT-ENTREE
                   REPLACING ALL "," BY "."
               COMPUTE WS-MONTANT =
                   FUNCTION NUMVAL(WS-MONTANT-ENTREE)
           END-IF.

       DEBITER-COMPTE.
           MOVE "DEBIT" TO WS-ETAPE
           EXEC SQL
               UPDATE COMPTE
               SET SOLDE = SOLDE
                   - CAST(:WS-MONTANT-TEXTE AS DECIMAL(12, 2))
               WHERE ID = :WS-EMETTEUR
                 AND SOLDE >= CAST(:WS-MONTANT-TEXTE AS DECIMAL(12, 2))
           END-EXEC
           IF SQLCODE NOT = 0
               MOVE SQLCODE TO WS-SQLCODE-ERREUR
               PERFORM ANNULER-VIREMENT
           END-IF.

       CREDITER-COMPTE.
           MOVE "CREDIT" TO WS-ETAPE
           EXEC SQL
               UPDATE COMPTE
               SET SOLDE = SOLDE
                   + CAST(:WS-MONTANT-TEXTE AS DECIMAL(12, 2))
               WHERE ID = :WS-BENEFICIAIRE
           END-EXEC
           IF SQLCODE NOT = 0
               MOVE SQLCODE TO WS-SQLCODE-ERREUR
               PERFORM ANNULER-VIREMENT
           END-IF.

       ENREGISTRER-VIREMENT.
           MOVE "INSERTION" TO WS-ETAPE
           EXEC SQL
               INSERT INTO VIREMENT
                   (EMETTEUR, BENEFICIAIRE, MONTANT)
               VALUES
                   (:WS-EMETTEUR, :WS-BENEFICIAIRE,
                    CAST(:WS-MONTANT-TEXTE AS DECIMAL(12, 2)))
           END-EXEC
           IF SQLCODE NOT = 0
               MOVE SQLCODE TO WS-SQLCODE-ERREUR
               PERFORM ANNULER-VIREMENT
           END-IF.

       ANNULER-VIREMENT.
           MOVE "N" TO WS-VIREMENT-OK
           EXEC SQL ROLLBACK END-EXEC
           IF SQLCODE = 0
               DISPLAY "VIREMENT ANNULE A L'ETAPE : " WS-ETAPE
               IF WS-SQLCODE-ERREUR NOT = 0
                   DISPLAY "SQLCODE : " WS-SQLCODE-ERREUR
               ELSE
                   DISPLAY "AUCUNE LIGNE MODIFIEE"
               END-IF
           ELSE
               DISPLAY "ERREUR ROLLBACK : " SQLCODE
           END-IF.

       AFFICHER-SOLDES.
           EXEC SQL
               SELECT CHAR(SOLDE, '.')
               INTO :WS-SOLDE-TEXTE
               FROM COMPTE
               WHERE ID = :WS-EMETTEUR
           END-EXEC
           IF SQLCODE = 0
               DISPLAY "SOLDE EMETTEUR : "
                   FUNCTION TRIM(WS-SOLDE-TEXTE)
           ELSE
               DISPLAY "ERREUR LECTURE SOLDE EMETTEUR : " SQLCODE
           END-IF
           EXEC SQL
               SELECT CHAR(SOLDE, '.')
               INTO :WS-SOLDE-TEXTE
               FROM COMPTE
               WHERE ID = :WS-BENEFICIAIRE
           END-EXEC
           IF SQLCODE = 0
               DISPLAY "SOLDE BENEFICIAIRE : "
                   FUNCTION TRIM(WS-SOLDE-TEXTE)
           ELSE
               DISPLAY "ERREUR LECTURE SOLDE BENEFICIAIRE : " SQLCODE
           END-IF.

       HISTORIQUE.
           DISPLAY "HISTORIQUE DES VIREMENTS"
           MOVE 0 TO WS-NB-VIREMENTS
           MOVE "N" TO WS-FIN-HISTORIQUE
           EXEC SQL
               OPEN CUR_VIREMENT
           END-EXEC
           IF SQLCODE = 0
               PERFORM UNTIL WS-FIN-HISTORIQUE = "O"
      * Lit le prochain virement et place ses champs dans les variables COBOL.
                   EXEC SQL
                       FETCH CUR_VIREMENT
                       INTO :WS-EMETTEUR, :WS-BENEFICIAIRE,
                            :WS-MONTANT-TEXTE
                   END-EXEC
                   EVALUATE SQLCODE
                       WHEN 0
                           ADD 1 TO WS-NB-VIREMENTS
                           DISPLAY "EMETTEUR : " WS-EMETTEUR
                               " | BENEFICIAIRE : " WS-BENEFICIAIRE
                               " | MONTANT : "
                               FUNCTION TRIM(WS-MONTANT-TEXTE)
                       WHEN 100
                           MOVE "O" TO WS-FIN-HISTORIQUE
                       WHEN OTHER
                           DISPLAY "ERREUR LECTURE HISTORIQUE : "
                               SQLCODE
                           MOVE "O" TO WS-FIN-HISTORIQUE
                   END-EVALUATE
               END-PERFORM
               IF WS-NB-VIREMENTS = 0
                   DISPLAY "AUCUN VIREMENT ENREGISTRE"
               END-IF
               EXEC SQL CLOSE CUR_VIREMENT END-EXEC
               IF SQLCODE NOT = 0
                   DISPLAY "ERREUR FERMETURE CURSEUR : " SQLCODE
               END-IF
               EXEC SQL COMMIT END-EXEC
               IF SQLCODE NOT = 0
                   DISPLAY "ERREUR FIN TRANSACTION : " SQLCODE
               END-IF
           ELSE
               DISPLAY "ERREUR OUVERTURE CURSEUR : " SQLCODE
           END-IF
           EXIT PARAGRAPH.

       RETOUR-AU-MENU.
           EXIT.
