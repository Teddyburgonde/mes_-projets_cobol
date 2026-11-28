       IDENTIFICATION DIVISION.
       PROGRAM-ID. WAV-CUTTER.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WAV-FILE ASSIGN TO WS-INPUT-WAV-PATH
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-WAV-STATUS.

           SELECT OUTPUT-WAV-FILE ASSIGN TO WS-OUTPUT-WAV-PATH
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-OUTPUT-WAV-STATUS.

           

       DATA DIVISION.
       FILE SECTION.
       FD WAV-FILE.
       01 WAV-RECORD PIC X.
       FD OUTPUT-WAV-FILE.
       01 OUTPUT-WAV-RECORD PIC X.

       WORKING-STORAGE SECTION.
       01 WS-INPUT-WAV-PATH PIC X(255).
       01 WS-OUTPUT-WAV-PATH PIC X(255).
       01 WS-WAV-STATUS PIC XX.
       01 WS-OUTPUT-WAV-STATUS PIC XX.
       01 WS-RIFF-ID PIC X(4).
       01 WS-INDEX   PIC 9.
       01 WS-RIFF-SIZE PIC X(4).
       01 WS-OUTPUT-RIFF-SIZE PIC 9(10) COMP-5 VALUE 0.
       01 WS-OUTPUT-RIFF-QUOTIENT PIC 9(10) COMP-5 VALUE 0.
       01 WS-OUTPUT-BYTE-1 PIC 9(3) COMP-5 VALUE 0.
       01 WS-OUTPUT-BYTE-2 PIC 9(3) COMP-5 VALUE 0.
       01 WS-OUTPUT-BYTE-3 PIC 9(3) COMP-5 VALUE 0.
       01 WS-OUTPUT-BYTE-4 PIC 9(3) COMP-5 VALUE 0.
       01 WS-WAVE-ID PIC X(4).
       01 WS-CHUNK-ID PIC X(4).
       01 WS-CHUNK-SIZE-RAW PIC X(4).
       01 WS-CHUNK-SIZE PIC 9(10) COMP-5 VALUE 0.
       01 WS-BYTE-1 PIC 9(3) COMP-5.
       01 WS-BYTE-2 PIC 9(3) COMP-5.
       01 WS-BYTE-3 PIC 9(3) COMP-5.
       01 WS-BYTE-4 PIC 9(3) COMP-5.
       01 WS-DATA-FOUND PIC X VALUE "N".
       01 WS-FMT-FOUND PIC X VALUE "N".
       01 WS-AUDIO-FORMAT-RAW PIC X(2).
       01 WS-AUDIO-FORMAT PIC 9(5) COMP-5 VALUE 0.
       01 WS-NUM-CHANNELS-RAW PIC X(2).
       01 WS-NUM-CHANNELS PIC 9(5) COMP-5 VALUE 0.
       01 WS-SAMPLE-RATE-RAW PIC X(4).
       01 WS-SAMPLE-RATE PIC 9(10) COMP-5 VALUE 0.
       01 WS-OUTPUT-SAMPLE-RATE-QUOTIENT PIC 9(10) COMP-5 VALUE 0.
       01 WS-BYTE-RATE-RAW PIC X(4).
       01 WS-BYTE-RATE PIC 9(10) COMP-5 VALUE 0.
       01 WS-OUTPUT-BYTE-RATE-QUOTIENT PIC 9(10) COMP-5 VALUE 0.
       01 WS-OUTPUT-DATA-QUOTIENT PIC 9(10) COMP-5 VALUE 0.
       01 WS-BLOCK-ALIGN-RAW PIC X(2).
       01 WS-BLOCK-ALIGN PIC 9(5) COMP-5 VALUE 0.
       01 WS-BITS-PER-SAMPLE-RAW PIC X(2).
       01 WS-BITS-PER-SAMPLE PIC 9(5) COMP-5 VALUE 0.
       01 WS-SKIP-INDEX PIC 9(10) COMP-5 VALUE 0.
       01 WS-DATA-SIZE PIC 9(10) COMP-5 VALUE 0.
       01 WS-CURRENT-POSITION PIC 9(10) COMP-5 VALUE 0.
       01 WS-DATA-START-POSITION PIC 9(10) COMP-5 VALUE 0.
       01 WS-START-TIME PIC 9(5) COMP-5 VALUE 0.
       01 WS-END-TIME PIC 9(5) COMP-5 VALUE 0.
       01 WS-START-BYTE PIC 9(10) COMP-5 VALUE 0.
       01 WS-END-BYTE   PIC 9(10) COMP-5 VALUE 0.
       01 WS-BYTES-TO-COPY PIC 9(10) COMP-5 VALUE 0.
       01 WS-AUDIO-SKIP-INDEX PIC 9(10) COMP-5 VALUE 0.
       01 WS-COPY-INDEX       PIC 9(10) COMP-5 VALUE 0.
       01 WS-OUTPUT-RIFF-ID PIC X(4) VALUE "RIFF".
       01 WS-OUTPUT-WAVE-ID PIC X(4) VALUE "WAVE".
       01 WS-OUTPUT-FMT-ID PIC X(4) VALUE "fmt ".
       01 WS-OUTPUT-DATA-ID PIC X(4) VALUE "data".

       LOCAL-STORAGE SECTION.

       LINKAGE SECTION.

       PROCEDURE DIVISION.

      * Demander le chemin du fichier WAV source à ouvrir.
           DISPLAY "Chemin du fichier WAV source : "
           ACCEPT WS-INPUT-WAV-PATH
      * Ouvrw le fichier WAV source avant de lire son contenu.
           PERFORM OPEN-INPUT-WAV-FILE

      * Lire l'identifiant du conteneur RIFF.
           PERFORM READ-RIFF-HEADER
      * Vérifie que la signature correspond au format RIFF.
           PERFORM VALIDATE-RIFF-SIGNATURE
      * Lire la taille RIFF et l'identifiant WAVE.
           PERFORM READ-WAVE-SIGNATURE
      * Vérifie que la signature correspond au format WAVE.
           PERFORM VALIDATE-WAVE-SIGNATURE

      * Recherche et identifie les blocs du fichier WAV.
           PERFORM FIND-WAV-CHUNKS

      * Vérifie que les blocs fmt et data ont été trouvés.
           PERFORM VALIDATE-REQUIRED-CHUNKS

      * Demande à l'utilisateur les temps de début et de fin.
           PERFORM GET-CUT-TIMES
           
      * Calcul les positions de découpe correspondantes.
           PERFORM CALCULATE-CUT-POSITIONS

      * Vérifie que les positions de découpe sont valides.
           PERFORM VALIDATE-CUT-POSITIONS

      * Demander le chemin du fichier WAV découpé à créer.
           DISPLAY "Chemin du fichier WAV de sortie : "
           ACCEPT WS-OUTPUT-WAV-PATH
      * Créer le fichier WAV de sortie.
           PERFORM CREATE-OUTPUT-WAV-FILE
      * Écris l'en-tête du nouveau fichier WAV.
           PERFORM WRITE-OUTPUT-WAV-HEADER
      * Copie les données audio sélectionnées dans le fichier de sortie.
           PERFORM COPY-AUDIO-DATA
           
           CLOSE OUTPUT-WAV-FILE
           CLOSE WAV-FILE
           STOP RUN.

      * Ouvre le fichier WAV source en lecture.
       OPEN-INPUT-WAV-FILE.
           OPEN INPUT WAV-FILE
           IF WS-WAV-STATUS NOT = "00"
               DISPLAY "Erreur ouverture fichier : " WS-WAV-STATUS
               STOP RUN
           END-IF.

      * Lit les quatre premiers octets du fichier dans WS-RIFF-ID.
       READ-RIFF-HEADER.
           PERFORM VARYING WS-INDEX FROM 1 BY 1
               UNTIL WS-INDEX > 4
               READ WAV-FILE
                   AT END
                       DISPLAY "Erreur : en-tête RIFF incomplet"
                       STOP RUN
                   NOT AT END
                       MOVE WAV-RECORD
                           TO WS-RIFF-ID(WS-INDEX:1)
                       ADD 1 TO WS-CURRENT-POSITION
               END-READ
           END-PERFORM.

      * Vérifie que les quatre octets lus correspondent à "RIFF".
       VALIDATE-RIFF-SIGNATURE.
           IF WS-RIFF-ID NOT = "RIFF"
               DISPLAY "Erreur : ce n'est pas un fichier RIFF"
               STOP RUN
           END-IF.

      * Lit la taille RIFF puis les quatre octets de la signature WAVE.
       READ-WAVE-SIGNATURE.
           PERFORM VARYING WS-INDEX FROM 1 BY 1
               UNTIL WS-INDEX > 4
               READ WAV-FILE
                   AT END
                       DISPLAY "Erreur : en-tête WAV incomplet"
                       STOP RUN
                    NOT AT END
                       MOVE WAV-RECORD
                           TO WS-RIFF-SIZE(WS-INDEX:1)
                       ADD 1 TO WS-CURRENT-POSITION
               END-READ
           END-PERFORM
           PERFORM VARYING WS-INDEX FROM 1 BY 1
               UNTIL WS-INDEX > 4
               READ WAV-FILE
                   AT END
                       DISPLAY "Erreur : en-tête WAVE incomplet"
                       STOP RUN
                    NOT AT END
                       MOVE WAV-RECORD
                           TO WS-WAVE-ID(WS-INDEX:1)
                       ADD 1 TO WS-CURRENT-POSITION
                   END-READ
           END-PERFORM.

      * Vérifie que les quatre octets lus correspondent à "WAVE".
       VALIDATE-WAVE-SIGNATURE.
           IF WS-WAVE-ID NOT = "WAVE"
               DISPLAY "Erreur : ce n'est pas un fichier WAVE"
               STOP RUN
           END-IF.

      * Lit un en-tête de bloc WAV et identifie son type.
       FIND-WAV-CHUNKS.
           PERFORM UNTIL WS-DATA-FOUND = "Y"
      * À chaque tour, lire l'identifiant et la taille du bloc suivant.
               PERFORM READ-CHUNK-HEADER
      * Convertit la taille brute du bloc en valeur numérique.
               PERFORM CONVERT-CHUNK-SIZE
      * Choisir le traitement à effectuer selon l'identifiant lu.
               IF WS-CHUNK-ID = "fmt "
                   PERFORM VARYING WS-INDEX FROM 1 BY 1
                       UNTIL WS-INDEX > 2
                       READ WAV-FILE
                           AT END
                              DISPLAY "Erreur : deux octets attendus"
                               STOP RUN
                           NOT AT END
                               MOVE WAV-RECORD
                                   TO WS-AUDIO-FORMAT-RAW(WS-INDEX:1)
                               ADD 1 TO WS-CURRENT-POSITION
                       END-READ
                   END-PERFORM
                   COMPUTE WS-BYTE-1 =
                       FUNCTION ORD(WS-AUDIO-FORMAT-RAW(1:1)) - 1
                   COMPUTE WS-BYTE-2 =
                       FUNCTION ORD(WS-AUDIO-FORMAT-RAW(2:1)) - 1
                   COMPUTE WS-AUDIO-FORMAT =
                       WS-BYTE-1
                       + (WS-BYTE-2 * 256)

                   PERFORM VARYING WS-INDEX FROM 1 BY 1
                       UNTIL WS-INDEX > 2
                       READ WAV-FILE
                           AT END
                               DISPLAY "Erreur : deux octets attendus"
                               STOP RUN
                           NOT AT END
                               MOVE WAV-RECORD
                                   TO WS-NUM-CHANNELS-RAW(WS-INDEX:1)
                               ADD 1 TO WS-CURRENT-POSITION
                       END-READ
                   END-PERFORM
                   COMPUTE WS-BYTE-1 =
                       FUNCTION ORD(WS-NUM-CHANNELS-RAW(1:1)) - 1
                   COMPUTE WS-BYTE-2 =
                       FUNCTION ORD(WS-NUM-CHANNELS-RAW(2:1)) - 1
                   COMPUTE WS-NUM-CHANNELS =
                       WS-BYTE-1
                       + (WS-BYTE-2 * 256)
                   PERFORM VARYING WS-INDEX FROM 1 BY 1
                       UNTIL WS-INDEX > 4
                       READ WAV-FILE
                           AT END
                               DISPLAY "Erreur : quatre octets attendus"
                               STOP RUN
                           NOT AT END
                               MOVE WAV-RECORD
                                   TO WS-SAMPLE-RATE-RAW(WS-INDEX:1)
                               ADD 1 TO WS-CURRENT-POSITION
                       END-READ
                   END-PERFORM
                   COMPUTE WS-BYTE-1 =
                       FUNCTION ORD(WS-SAMPLE-RATE-RAW(1:1)) - 1
                   COMPUTE WS-BYTE-2 =
                       FUNCTION ORD(WS-SAMPLE-RATE-RAW(2:1)) - 1
                   COMPUTE WS-BYTE-3 =
                       FUNCTION ORD(WS-SAMPLE-RATE-RAW(3:1)) - 1
                   COMPUTE WS-BYTE-4 =
                       FUNCTION ORD(WS-SAMPLE-RATE-RAW(4:1)) - 1
                   COMPUTE WS-SAMPLE-RATE =
                       WS-BYTE-1
                       + (WS-BYTE-2 * 256)
                       + (WS-BYTE-3 * 65536)
                       + (WS-BYTE-4 * 16777216)
                   PERFORM VARYING WS-INDEX FROM 1 BY 1
                       UNTIL WS-INDEX > 4
                       READ WAV-FILE
                           AT END
                               DISPLAY "Erreur : quatre octets attendus"
                               STOP RUN
                           NOT AT END
                               MOVE WAV-RECORD
                                   TO WS-BYTE-RATE-RAW(WS-INDEX:1)
                               ADD 1 TO WS-CURRENT-POSITION
                       END-READ
                   END-PERFORM
                   COMPUTE WS-BYTE-1 =
                       FUNCTION ORD(WS-BYTE-RATE-RAW(1:1)) - 1
                   COMPUTE WS-BYTE-2 =
                       FUNCTION ORD(WS-BYTE-RATE-RAW(2:1)) - 1
                   COMPUTE WS-BYTE-3 =
                       FUNCTION ORD(WS-BYTE-RATE-RAW(3:1)) - 1
                   COMPUTE WS-BYTE-4 =
                       FUNCTION ORD(WS-BYTE-RATE-RAW(4:1)) - 1
                   COMPUTE WS-BYTE-RATE =
                       WS-BYTE-1
                       + (WS-BYTE-2 * 256)
                       + (WS-BYTE-3 * 65536)
                       + (WS-BYTE-4 * 16777216)
                   PERFORM VARYING WS-INDEX FROM 1 BY 1
                       UNTIL WS-INDEX > 2
                       READ WAV-FILE
                           AT END
                               DISPLAY "Erreur : deux octets attendus"
                               STOP RUN
                           NOT AT END
                               MOVE WAV-RECORD
                                   TO WS-BLOCK-ALIGN-RAW(WS-INDEX:1)
                               ADD 1 TO WS-CURRENT-POSITION
                       END-READ
                   END-PERFORM
                   COMPUTE WS-BYTE-1 =
                       FUNCTION ORD(WS-BLOCK-ALIGN-RAW(1:1)) - 1
                   COMPUTE WS-BYTE-2 =
                       FUNCTION ORD(WS-BLOCK-ALIGN-RAW(2:1)) - 1
                   COMPUTE WS-BLOCK-ALIGN =
                       WS-BYTE-1
                       + (WS-BYTE-2 * 256)
                   PERFORM VARYING WS-INDEX FROM 1 BY 1
                       UNTIL WS-INDEX > 2
                       READ WAV-FILE
                           AT END
                               DISPLAY "Erreur : deux octets attendus"
                               STOP RUN
                           NOT AT END
                               MOVE WAV-RECORD
                                   TO WS-BITS-PER-SAMPLE-RAW(WS-INDEX:1)
                               ADD 1 TO WS-CURRENT-POSITION
                       END-READ
                   END-PERFORM
                   COMPUTE WS-BYTE-1 =
                       FUNCTION ORD(WS-BITS-PER-SAMPLE-RAW(1:1)) - 1
                   COMPUTE WS-BYTE-2 =
                       FUNCTION ORD(WS-BITS-PER-SAMPLE-RAW(2:1)) - 1
                   COMPUTE WS-BITS-PER-SAMPLE =
                       WS-BYTE-1
                       + (WS-BYTE-2 * 256)
                   PERFORM VALIDATE-FMT-CHUNK
                   MOVE "Y" TO WS-FMT-FOUND
               ELSE
                   IF WS-CHUNK-ID = "data"
                       PERFORM PROCESS-DATA-CHUNK
                   ELSE
                       PERFORM SKIP-UNKNOWN-CHUNK
                   END-IF
               END-IF
           END-PERFORM.


      * Lit l'identifiant et la taille brute d'un bloc WAV.
       READ-CHUNK-HEADER.
           PERFORM VARYING WS-INDEX FROM 1 BY 1
               UNTIL WS-INDEX > 4
               READ WAV-FILE
                   AT END
                       DISPLAY "Erreur : identifiant de bloc incomplet"
                       STOP RUN
                   NOT AT END
                       MOVE WAV-RECORD
                           TO WS-CHUNK-ID(WS-INDEX:1)
                       ADD 1 TO WS-CURRENT-POSITION
               END-READ
           END-PERFORM
           PERFORM VARYING WS-INDEX FROM 1 BY 1
               UNTIL WS-INDEX > 4
               READ WAV-FILE
                   AT END
                       DISPLAY "Erreur : taille du bloc WAV incomplète"
                       STOP RUN
                   NOT AT END
                       MOVE WAV-RECORD
                           TO WS-CHUNK-SIZE-RAW(WS-INDEX:1)
                       ADD 1 TO WS-CURRENT-POSITION
               END-READ
           END-PERFORM.

      * Convertit les quatre octets little-endian de la taille du bloc.
       CONVERT-CHUNK-SIZE.
      * Convertit séparément chaque octet brut en valeur numérique.
           COMPUTE WS-BYTE-1 =
               FUNCTION ORD(WS-CHUNK-SIZE-RAW(1:1)) - 1
           COMPUTE WS-BYTE-2 =
               FUNCTION ORD(WS-CHUNK-SIZE-RAW(2:1)) - 1
           COMPUTE WS-BYTE-3 =
               FUNCTION ORD(WS-CHUNK-SIZE-RAW(3:1)) - 1
           COMPUTE WS-BYTE-4 =
               FUNCTION ORD(WS-CHUNK-SIZE-RAW(4:1)) - 1
      * Reconstitue la taille complète du bloc au format little-endian.
           COMPUTE WS-CHUNK-SIZE =
                   WS-BYTE-1
                   + (WS-BYTE-2 * 256)
                   + (WS-BYTE-3 * 65536)
                   + (WS-BYTE-4 * 16777216).
      * Vérifie que le bloc fmt est compatible avec le programme.
       VALIDATE-FMT-CHUNK.
               IF WS-AUDIO-FORMAT NOT EQUAL TO 1
                   DISPLAY "Erreur: format non PCM"
                   STOP RUN
               END-IF
               IF WS-BITS-PER-SAMPLE NOT EQUAL TO 16
                   DISPLAY "Erreur : fichier non compatible"
                   STOP RUN
               END-IF
               IF WS-NUM-CHANNELS LESS THAN OR EQUAL TO 0
                   DISPLAY "Erreur : nombre de canaux invalide"
                   STOP RUN
               END-IF.

      * Ignore le contenu et l'éventuel octet de remplissage d'un
      * bloc WAV inconnu.
       SKIP-UNKNOWN-CHUNK.
           PERFORM VARYING WS-SKIP-INDEX FROM 1 BY 1
               UNTIL WS-SKIP-INDEX GREATER THAN WS-CHUNK-SIZE
               READ WAV-FILE

               AT END
                    DISPLAY "Erreur : fin de fichier : bloc inconnu"
                    STOP RUN
               NOT AT END
                    ADD 1 TO WS-CURRENT-POSITION
               END-READ
           END-PERFORM.
      * Si la taille est impaire
           IF FUNCTION MOD(WS-CHUNK-SIZE 2) = 1
              READ WAV-FILE
              AT END
                   DISPLAY "Erreur : octet de remplissage manquant"
                   STOP RUN
              NOT AT END
                   ADD 1 TO WS-CURRENT-POSITION
              END-READ
           END-IF.

      * Vérifie que les blocs fmt et data ont été trouvés.
       VALIDATE-REQUIRED-CHUNKS.
           IF WS-FMT-FOUND NOT EQUAL TO "Y"
                DISPLAY "Erreur : bloc fmt manquant"
                STOP RUN
           END-IF
           IF WS-DATA-FOUND NOT EQUAL TO "Y"
               DISPLAY "Erreur : bloc data manquant"
               STOP RUN
           END-IF.

      * Mémorise la taille et la position de début des données audio.
       PROCESS-DATA-CHUNK.
           MOVE "Y" TO WS-DATA-FOUND
           MOVE WS-CHUNK-SIZE TO WS-DATA-SIZE
           MOVE WS-CURRENT-POSITION TO WS-DATA-START-POSITION.

       CALCULATE-CUT-POSITIONS.
           COMPUTE WS-START-BYTE = WS-START-TIME * WS-BYTE-RATE
           COMPUTE WS-END-BYTE = WS-END-TIME * WS-BYTE-RATE
           COMPUTE WS-BYTES-TO-COPY = WS-END-BYTE - WS-START-BYTE.


      * Vérifie que la découpe reste dans les données audio.
       VALIDATE-CUT-POSITIONS.
           IF WS-START-BYTE GREATER THAN OR EQUAL TO WS-END-BYTE
               OR WS-END-BYTE GREATER THAN WS-DATA-SIZE
               DISPLAY "Erreur : positions de découpe invalides"
               STOP RUN
           END-IF.
      
      * Ignore le début non désiré puis copie l'extrait audio demandé.
       COPY-AUDIO-DATA.
      * Ignore les octets audio avant la position de début demandée.
           PERFORM VARYING WS-AUDIO-SKIP-INDEX FROM 1 BY 1 
               UNTIL WS-AUDIO-SKIP-INDEX > WS-START-BYTE
               READ WAV-FILE
                   AT END
                       DISPLAY "Erreur : début invalide"
                       STOP RUN 
                   NOT AT END
                       ADD 1 TO WS-CURRENT-POSITION
                   END-READ
           END-PERFORM.
               
      * Recopie les octets audio sélectionnés dans le fichier de sortie.
           PERFORM VARYING WS-COPY-INDEX FROM 1 BY 1
               UNTIL WS-COPY-INDEX > WS-BYTES-TO-COPY
               READ WAV-FILE
                   AT END
                        DISPLAY "Erreur : audio incomplet"
                        STOP RUN
                   NOT AT END
                       MOVE WAV-RECORD TO OUTPUT-WAV-RECORD
                       WRITE OUTPUT-WAV-RECORD
                       ADD 1 TO WS-CURRENT-POSITION
               END-READ
           END-PERFORM.
       

      * Crée et ouvre le fichier WAV de sortie en écriture.
       CREATE-OUTPUT-WAV-FILE.
           OPEN OUTPUT OUTPUT-WAV-FILE
           IF WS-OUTPUT-WAV-STATUS NOT = "00"
               DISPLAY "Erreur : création du fichier de sortie : "
                   WS-OUTPUT-WAV-STATUS
               STOP RUN
           END-IF.
       
      * Écrit l'en-tête WAV du fichier de sortie.
       WRITE-OUTPUT-WAV-HEADER.
      * Calcule la taille RIFF et écrit la signature "RIFF".
           COMPUTE WS-OUTPUT-RIFF-SIZE = 36 + WS-BYTES-TO-COPY
           PERFORM VARYING WS-INDEX FROM 1 BY 1 
               UNTIL WS-INDEX > 4
               MOVE WS-OUTPUT-RIFF-ID(WS-INDEX:1)
                   TO OUTPUT-WAV-RECORD
                WRITE OUTPUT-WAV-RECORD
           END-PERFORM.
      * Convertit puis écrit la taille RIFF sur quatre octets little-endian.
           COMPUTE WS-OUTPUT-BYTE-1 = 
               FUNCTION MOD(WS-OUTPUT-RIFF-SIZE 256).
           COMPUTE WS-OUTPUT-RIFF-QUOTIENT = WS-OUTPUT-RIFF-SIZE / 256.
           COMPUTE WS-OUTPUT-BYTE-2 = 
               FUNCTION MOD(WS-OUTPUT-RIFF-QUOTIENT 256).
           COMPUTE WS-OUTPUT-RIFF-QUOTIENT = 
               WS-OUTPUT-RIFF-QUOTIENT / 256.
           COMPUTE WS-OUTPUT-BYTE-3 =
               FUNCTION MOD(WS-OUTPUT-RIFF-QUOTIENT 256).
           COMPUTE WS-OUTPUT-RIFF-QUOTIENT = 
               WS-OUTPUT-RIFF-QUOTIENT / 256.
           MOVE WS-OUTPUT-RIFF-QUOTIENT TO WS-OUTPUT-BYTE-4.
           MOVE FUNCTION CHAR(WS-OUTPUT-BYTE-1 + 1) 
               TO OUTPUT-WAV-RECORD.
           WRITE OUTPUT-WAV-RECORD.
           MOVE FUNCTION CHAR(WS-OUTPUT-BYTE-2 + 1)
               TO OUTPUT-WAV-RECORD
           WRITE OUTPUT-WAV-RECORD
           MOVE FUNCTION CHAR(WS-OUTPUT-BYTE-3 + 1)
               TO OUTPUT-WAV-RECORD
           WRITE OUTPUT-WAV-RECORD
           MOVE FUNCTION CHAR(WS-OUTPUT-BYTE-4 + 1)
               TO OUTPUT-WAV-RECORD
           WRITE OUTPUT-WAV-RECORD
      * Écrit la signature "WAVE".
           PERFORM VARYING WS-INDEX FROM 1 BY 1 
               UNTIL WS-INDEX > 4
               MOVE WS-OUTPUT-WAVE-ID(WS-INDEX:1)
                   TO OUTPUT-WAV-RECORD
                WRITE OUTPUT-WAV-RECORD
           END-PERFORM.
      * Écrit l'identifiant du bloc "fmt ".
           PERFORM VARYING WS-INDEX FROM 1 BY 1 
               UNTIL WS-INDEX > 4
               MOVE WS-OUTPUT-FMT-ID(WS-INDEX:1)
                   TO OUTPUT-WAV-RECORD
                WRITE OUTPUT-WAV-RECORD
           END-PERFORM.
      * Écrit la taille fixe de 16 octets du bloc fmt.
           MOVE FUNCTION CHAR(16 + 1) TO OUTPUT-WAV-RECORD.
           WRITE OUTPUT-WAV-RECORD.
           MOVE FUNCTION CHAR(0 + 1) TO OUTPUT-WAV-RECORD.
           WRITE OUTPUT-WAV-RECORD.
           MOVE FUNCTION CHAR(0 + 1) TO OUTPUT-WAV-RECORD.
           WRITE OUTPUT-WAV-RECORD.
           MOVE FUNCTION CHAR(0 + 1) TO OUTPUT-WAV-RECORD.
           WRITE OUTPUT-WAV-RECORD.
      * Convertit puis écrit le format audio sur deux octets little-endian.
           COMPUTE WS-OUTPUT-BYTE-1 =
               FUNCTION MOD(WS-AUDIO-FORMAT 256).
           COMPUTE WS-OUTPUT-BYTE-2 = WS-AUDIO-FORMAT / 256.
           MOVE FUNCTION CHAR(WS-OUTPUT-BYTE-1 + 1)
               TO OUTPUT-WAV-RECORD.
           WRITE OUTPUT-WAV-RECORD.
           MOVE FUNCTION CHAR(WS-OUTPUT-BYTE-2 + 1)
               TO OUTPUT-WAV-RECORD.
           WRITE OUTPUT-WAV-RECORD.
      * Convertit puis écrit le nombre de canaux sur deux octets little-endian.
           COMPUTE WS-OUTPUT-BYTE-1 =
               FUNCTION MOD(WS-NUM-CHANNELS 256).
           COMPUTE WS-OUTPUT-BYTE-2 = WS-NUM-CHANNELS / 256.
           MOVE FUNCTION CHAR(WS-OUTPUT-BYTE-1 + 1)
               TO OUTPUT-WAV-RECORD.
           WRITE OUTPUT-WAV-RECORD.
           MOVE FUNCTION CHAR(WS-OUTPUT-BYTE-2 + 1)
               TO OUTPUT-WAV-RECORD.
           WRITE OUTPUT-WAV-RECORD.
      * Convertit puis écrit la fréquence sur quatre octets little-endian.
           COMPUTE WS-OUTPUT-BYTE-1 = 
               FUNCTION MOD(WS-SAMPLE-RATE 256).
           COMPUTE WS-OUTPUT-SAMPLE-RATE-QUOTIENT = WS-SAMPLE-RATE / 256.
           COMPUTE WS-OUTPUT-BYTE-2 = 
               FUNCTION MOD(WS-OUTPUT-SAMPLE-RATE-QUOTIENT 256).
           COMPUTE WS-OUTPUT-SAMPLE-RATE-QUOTIENT = 
               WS-OUTPUT-SAMPLE-RATE-QUOTIENT / 256.
           COMPUTE WS-OUTPUT-BYTE-3 =
               FUNCTION MOD(WS-OUTPUT-SAMPLE-RATE-QUOTIENT 256).
           COMPUTE WS-OUTPUT-SAMPLE-RATE-QUOTIENT = 
               WS-OUTPUT-SAMPLE-RATE-QUOTIENT / 256.
           MOVE WS-OUTPUT-SAMPLE-RATE-QUOTIENT TO WS-OUTPUT-BYTE-4.
           MOVE FUNCTION CHAR(WS-OUTPUT-BYTE-1 + 1) 
               TO OUTPUT-WAV-RECORD.
           WRITE OUTPUT-WAV-RECORD.
           MOVE FUNCTION CHAR(WS-OUTPUT-BYTE-2 + 1)
               TO OUTPUT-WAV-RECORD
           WRITE OUTPUT-WAV-RECORD
           MOVE FUNCTION CHAR(WS-OUTPUT-BYTE-3 + 1)
               TO OUTPUT-WAV-RECORD
           WRITE OUTPUT-WAV-RECORD
           MOVE FUNCTION CHAR(WS-OUTPUT-BYTE-4 + 1)
               TO OUTPUT-WAV-RECORD
           WRITE OUTPUT-WAV-RECORD.
      * Convertit puis écrit le débit d'octets sur quatre octets little-endian.
           COMPUTE WS-OUTPUT-BYTE-1 = 
               FUNCTION MOD(WS-BYTE-RATE 256).
           COMPUTE WS-OUTPUT-BYTE-RATE-QUOTIENT = WS-BYTE-RATE / 256.
           COMPUTE WS-OUTPUT-BYTE-2 = 
               FUNCTION MOD(WS-OUTPUT-BYTE-RATE-QUOTIENT 256).
           COMPUTE WS-OUTPUT-BYTE-RATE-QUOTIENT = 
               WS-OUTPUT-BYTE-RATE-QUOTIENT / 256.
           COMPUTE WS-OUTPUT-BYTE-3 =
               FUNCTION MOD(WS-OUTPUT-BYTE-RATE-QUOTIENT 256).
           COMPUTE WS-OUTPUT-BYTE-RATE-QUOTIENT = 
               WS-OUTPUT-BYTE-RATE-QUOTIENT / 256.
           MOVE WS-OUTPUT-BYTE-RATE-QUOTIENT TO WS-OUTPUT-BYTE-4.
           MOVE FUNCTION CHAR(WS-OUTPUT-BYTE-1 + 1) 
               TO OUTPUT-WAV-RECORD.
           WRITE OUTPUT-WAV-RECORD.
           MOVE FUNCTION CHAR(WS-OUTPUT-BYTE-2 + 1)
               TO OUTPUT-WAV-RECORD
           WRITE OUTPUT-WAV-RECORD
           MOVE FUNCTION CHAR(WS-OUTPUT-BYTE-3 + 1)
               TO OUTPUT-WAV-RECORD
           WRITE OUTPUT-WAV-RECORD
           MOVE FUNCTION CHAR(WS-OUTPUT-BYTE-4 + 1)
               TO OUTPUT-WAV-RECORD
           WRITE OUTPUT-WAV-RECORD.
      * Convertit puis écrit l'alignement des blocs sur deux octets little-endian.
           COMPUTE WS-OUTPUT-BYTE-1 =
               FUNCTION MOD(WS-BLOCK-ALIGN 256).
           COMPUTE WS-OUTPUT-BYTE-2 = WS-BLOCK-ALIGN / 256.
           MOVE FUNCTION CHAR(WS-OUTPUT-BYTE-1 + 1)
               TO OUTPUT-WAV-RECORD.
           WRITE OUTPUT-WAV-RECORD.
           MOVE FUNCTION CHAR(WS-OUTPUT-BYTE-2 + 1)
               TO OUTPUT-WAV-RECORD.
           WRITE OUTPUT-WAV-RECORD.
      * Convertit puis écrit les bits par échantillon sur deux octets little-endian.
           COMPUTE WS-OUTPUT-BYTE-1 =
               FUNCTION MOD(WS-BITS-PER-SAMPLE 256).
           COMPUTE WS-OUTPUT-BYTE-2 = WS-BITS-PER-SAMPLE / 256.
           MOVE FUNCTION CHAR(WS-OUTPUT-BYTE-1 + 1)
               TO OUTPUT-WAV-RECORD.
           WRITE OUTPUT-WAV-RECORD.
           MOVE FUNCTION CHAR(WS-OUTPUT-BYTE-2 + 1)
               TO OUTPUT-WAV-RECORD.
           WRITE OUTPUT-WAV-RECORD.
      * Écrit l'identifiant du bloc de données "data".
           PERFORM VARYING WS-INDEX FROM 1 BY 1
               UNTIL WS-INDEX > 4
               MOVE WS-OUTPUT-DATA-ID(WS-INDEX:1)
                   TO OUTPUT-WAV-RECORD
               WRITE OUTPUT-WAV-RECORD
           END-PERFORM.
      * Convertit puis écrit la taille des données audio sur quatre octets.
           COMPUTE WS-OUTPUT-BYTE-1 = 
               FUNCTION MOD(WS-BYTES-TO-COPY 256).
           COMPUTE WS-OUTPUT-DATA-QUOTIENT = WS-BYTES-TO-COPY / 256.
           COMPUTE WS-OUTPUT-BYTE-2 = 
               FUNCTION MOD(WS-OUTPUT-DATA-QUOTIENT 256).
           COMPUTE WS-OUTPUT-DATA-QUOTIENT = 
               WS-OUTPUT-DATA-QUOTIENT / 256.
           COMPUTE WS-OUTPUT-BYTE-3 =
               FUNCTION MOD(WS-OUTPUT-DATA-QUOTIENT 256).
           COMPUTE WS-OUTPUT-DATA-QUOTIENT = 
               WS-OUTPUT-DATA-QUOTIENT / 256.
           MOVE WS-OUTPUT-DATA-QUOTIENT TO WS-OUTPUT-BYTE-4.
           MOVE FUNCTION CHAR(WS-OUTPUT-BYTE-1 + 1) 
               TO OUTPUT-WAV-RECORD.
           WRITE OUTPUT-WAV-RECORD.
           MOVE FUNCTION CHAR(WS-OUTPUT-BYTE-2 + 1)
               TO OUTPUT-WAV-RECORD
           WRITE OUTPUT-WAV-RECORD
           MOVE FUNCTION CHAR(WS-OUTPUT-BYTE-3 + 1)
               TO OUTPUT-WAV-RECORD
           WRITE OUTPUT-WAV-RECORD
           MOVE FUNCTION CHAR(WS-OUTPUT-BYTE-4 + 1)
               TO OUTPUT-WAV-RECORD
           WRITE OUTPUT-WAV-RECORD.
           
      * Lit les temps de début et de fin saisis par l'utilisateur.
       GET-CUT-TIMES.
           DISPLAY "Début de la découpe (secondes) : "
           ACCEPT WS-START-TIME
           DISPLAY "Fin de la découpe (secondes) : "
           ACCEPT WS-END-TIME.
