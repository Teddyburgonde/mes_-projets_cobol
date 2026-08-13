       IDENTIFICATION DIVISION.
       PROGRAM-ID. CUB3D.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MAP-FILE ASSIGN TO "map.txt"
               ORGANIZATION LINE SEQUENTIAL
               FILE STATUS IS WS-MAP-STATUS.

           SELECT BOB-FILE ASSIGN TO "bob.rgb"
               ORGANIZATION BINARY SEQUENTIAL.
           SELECT WALL42-FILE ASSIGN TO "wall42.rgb"
               ORGANIZATION BINARY SEQUENTIAL.
           SELECT WALLC-FILE ASSIGN TO "wallc.rgb"
               ORGANIZATION BINARY SEQUENTIAL.
           SELECT WALLIBM-FILE ASSIGN TO "wallibm.rgb"
               ORGANIZATION BINARY SEQUENTIAL.

       DATA DIVISION.
       FILE SECTION.
       FD MAP-FILE.
       01 MAP-RECORD PIC X(200).

       FD BOB-FILE.
       01 BOB-RECORD PIC X(196608).

       FD WALL42-FILE.
       01 WALL42-RECORD PIC X(196608).

       FD WALLC-FILE.
       01 WALLC-RECORD PIC X(196608).

       FD WALLIBM-FILE.
       01 WALLIBM-RECORD PIC X(196608).


		
       WORKING-STORAGE SECTION.
       *> Initialisation de la map
       01 MAP-GRID.
           05 MAP-ROW OCCURS 10 TIMES PIC X(12).

       *> Initialisation du player
       01 PLAYER.
           05 PLAYER-X PIC 9(3)V9(2) VALUE 6.0.
           05 PLAYER-Y PIC 9(3)V9(2) VALUE 5.0.
           05 PLAYER-DIR-X PIC S9V9(4) VALUE 0.0000.
           05 PLAYER-DIR-Y PIC S9V9(4) VALUE -1.0000.
           05 PLAYER-PLANE-X PIC S9V9(4) VALUE 0.6600.
           05 PLAYER-PLANE-Y PIC S9V9(4) VALUE 0.0000.
       01 WS-MAP-STATUS PIC X(2).
       01 MAP-INDEX PIC 9(2) VALUE 1.
       01 PPM-HEADER PIC X(16).

       01 FRAMEBUFFER PIC X(360000).

       *> Direction du rayon
       01 RAY-DIR-X PIC S9V9(4).
       01 RAY-DIR-Y PIC S9V9(4).

       *> Ecart entre deux intersections de grille
       01 DELTA-DIST-X PIC S9(3)V9(4).
       01 DELTA-DIST-Y PIC S9(3)V9(4).
       *> Distance jusqu'à la prochaine grille
       01 SIDE-DIST-X PIC S9(3)V9(4).
       01 SIDE-DIST-Y PIC S9(3)V9(4).

       *> Direction du rayon
       01 STEP-X PIC S9(2).
       01 STEP-Y PIC S9(2).

       *> Case où le rayon est en ce moment pendant sa traversée.
       01 RAY-MAP-X PIC 9(2).
       01 RAY-MAP-Y PIC 9(2).

       *> Distance entre le joueur et le mur
       01 PERP-WALL-DIST PIC 9(3)V9(2).

       *> Position de la camera
       01 CAMERA-X PIC S9V9(4).
       *> Le numéro de colonne
       01 COLUMN-INDEX PIC 9(3).

       *> 0 = mur pas touché , 1 = mur touché
       01 HIT-WALL PIC 9 VALUE 0.

       *> Quel type de mur a été touché (horizontal ou vertical)
       *> 0 = vertical, 1 = horizontale
       01 HIT-WALL-ORIENTATION PIC 9 VALUE 0.

       01 PIXEL-INDEX PIC 9(7).

       *> la hauteur de la colonne du mur à l'écran (en pixels).
       01 WALL-COLUMN-HEIGHT PIC 9(3)V9(2).

       *> Coordonnée debut du mur
       01 WALL-Y-START PIC 9(3).

       *> Coordonnée fin du mur
       01 WALL-Y-END PIC 9(3).

       *> Ligne (verticale) en cours de dessin dans la colonne
       01 Y PIC 9(3).

       *> Touche lue
       01 INPUT-KEY PIC X VALUE X"00".

       *> FD pour stdin/stdout
       01 STDIN-FD PIC 9(4) VALUE 0.
       01 STDOUT-FD PIC 9(4) VALUE 1.

       *> Valeurs retournées par read/write
       01 RRET PIC S9(9) COMP.
       01 WRET PIC S9(9) COMP.

       *> Mettre le terminal en Raw mode avec timeout non-bloquant
       01 STTY-RAW-CMD PIC X(65) VALUE
           "sh -c 'test -t 0 && stty -echo -icanon min 0 time 0'".
       01 STTY-RAW PIC X(66).

       *> Remettre le terminal en mode normal
       01 STTY-SANE PIC X(80) VALUE
           "sh -c 'test -t 0 && stty sane'".

       *> Render sleep (16ms = 60 FPS)
       01 RENDER-SLEEP PIC S9(9) COMP-5 VALUE 16000.

       *> Flag pour quitter
       01 QUIT-FLAG PIC 9 VALUE 0.

       *> Valeur tmp de la direction du player
       01 OLD-DIR-X PIC S9V9(4).
       01 OLD-PLANE-X PIC S9V9(4).
       01 ROT-ANGLE PIC S9V9(4).

       *> Ancienne possition du player
       01 OLD-PLAYER-X PIC 9(3)V9(2).
       01 OLD-PLAYER-Y PIC 9(3)V9(2).

       *> Stocke les pixels pour chaque texture
       01 WALL-TEXTURE-BOB PIC X(196608).
       01 WALL-TEXTURE-WALL42 PIC X(196608).
       01 WALL-TEXTURE-WALLC PIC X(196608).
       01 WALL-TEXTURE-WALLIBM PIC X(196608).

       *> Variables pour les textures
       01 TEX-U PIC 9(3).
       01 TEX-V PIC 9(3).
       01 TEX-FRAC USAGE COMP-2.
       01 TEX-INDEX PIC 9(4).
       01 HIT-POSITION-X USAGE COMP-2.
       01 HIT-POSITION-Y USAGE COMP-2.
       01 TEXTURE-ID PIC 9.
       01 PIXEL-RGB PIC X(3).


       PROCEDURE DIVISION.
           *> Ouvrir le fichier en lecture
           OPEN INPUT MAP-FILE.

           IF WS-MAP-STATUS NOT = "00"
               DISPLAY "Error opening file."
           END-IF.

           PERFORM INIT-MAP.
           PERFORM LOAD-WALL-TEXTURES.

           *> Mettre le terminal en mode raw pour lire les touches
           PERFORM TERM-RAW

           *> Boucle de jeu principal - rendre et afficher chaque frame
           PERFORM UNTIL QUIT-FLAG = 1
               PERFORM POLL-INPUT
               PERFORM RENDER-FRAME
               PERFORM WRITE-PPM
               CALL "usleep" USING BY VALUE RENDER-SLEEP END-CALL
           END-PERFORM

           PERFORM TERM-SANE

           CLOSE MAP-FILE.
           STOP RUN.

       INIT-MAP.
           PERFORM UNTIL MAP-INDEX > 9
               *> Lire une ligne du fichier
               READ MAP-FILE
               NOT AT END
                   *> Si on a pu lire une ligne, l'afficher
                   MOVE MAP-RECORD TO MAP-ROW(MAP-INDEX)
                   ADD 1 TO MAP-INDEX
               AT END
                   MOVE 10 TO MAP-INDEX
               END-READ
           END-PERFORM.

       *> Remplissage du FRAMEBUFFER avec les couleurs du ciel et sol
       FILL-FRAMEBUFFER.
           *> Haut de l'ecran - Ciel bleu foncé
           PERFORM VARYING PIXEL-INDEX FROM 1 BY 3
               UNTIL PIXEL-INDEX > 180000
               MOVE X'46' TO FRAMEBUFFER(PIXEL-INDEX:1)
               MOVE X'82' TO FRAMEBUFFER(PIXEL-INDEX + 1:1)
               MOVE X'B4' TO FRAMEBUFFER(PIXEL-INDEX + 2:1)
           END-PERFORM

           *> Bas de l'ecran - Sol gris très foncé
           PERFORM VARYING PIXEL-INDEX FROM 180001 BY 3
               UNTIL PIXEL-INDEX > 360000
               MOVE X'3C' TO FRAMEBUFFER(PIXEL-INDEX:1)
               MOVE X'3C' TO FRAMEBUFFER(PIXEL-INDEX + 1:1)
               MOVE X'3C' TO FRAMEBUFFER(PIXEL-INDEX + 2:1)
           END-PERFORM.

       WRITE-PPM.
           MOVE "P6" TO PPM-HEADER(1:2).
           MOVE X'0A' TO PPM-HEADER(3:1).
           MOVE "400 300" TO PPM-HEADER(4:8).
           MOVE X'0A' TO PPM-HEADER(12:1).
           MOVE "255" TO PPM-HEADER(13:3).
           MOVE X'0A' TO PPM-HEADER(16:1).

           CALL "write" USING
               BY VALUE STDOUT-FD
               BY REFERENCE PPM-HEADER
               BY VALUE 16
           RETURNING WRET
           END-CALL

           CALL "write" USING
               BY VALUE STDOUT-FD
               BY REFERENCE FRAMEBUFFER
               BY VALUE 360000
           RETURNING WRET
           END-CALL.

       INITIALIZE-RAY-DIRECTION.
           COMPUTE CAMERA-X = (2 * COLUMN-INDEX / 400) - 1
           COMPUTE RAY-DIR-X = PLAYER-DIR-X +
               (CAMERA-X * PLAYER-PLANE-X)
           COMPUTE RAY-DIR-Y = PLAYER-DIR-Y +
               (CAMERA-X * PLAYER-PLANE-Y).

       INITIALIZE-DELTA-DISTANCES.
           IF RAY-DIR-X = 0
               MOVE 9.9999 TO DELTA-DIST-X
           ELSE
               COMPUTE DELTA-DIST-X = 1 / FUNCTION ABS(RAY-DIR-X)
           END-IF
           IF RAY-DIR-Y = 0
               MOVE 9.9999 TO DELTA-DIST-Y
           ELSE
               COMPUTE DELTA-DIST-Y = 1 / FUNCTION ABS(RAY-DIR-Y)
           END-IF.

       INITIALIZE-STEP.
           *> Rayon va à gauche
           IF RAY-DIR-X < 0
               MOVE -1 TO STEP-X
           *> Rayon va a droite
           ELSE
               MOVE 1 TO STEP-X
           END-IF
           *> Rayon va en arriere
           IF RAY-DIR-Y < 0
               MOVE -1 TO STEP-Y
           *> Rayon va vers avant
           ELSE
               MOVE 1 TO STEP-Y
           END-IF.

       INITIALIZE-RAY-MAP.
           MOVE FUNCTION INTEGER(PLAYER-X) TO RAY-MAP-X
           MOVE FUNCTION INTEGER(PLAYER-Y) TO RAY-MAP-Y.

       INITIALIZE-SIDE-DISTANCES.
           IF RAY-DIR-X < 0
               COMPUTE SIDE-DIST-X = (PLAYER-X - RAY-MAP-X) *
               DELTA-DIST-X
           ELSE
               COMPUTE SIDE-DIST-X = (RAY-MAP-X + 1 - PLAYER-X) *
               DELTA-DIST-X
           END-IF
           IF RAY-DIR-Y < 0
               COMPUTE SIDE-DIST-Y = (PLAYER-Y - RAY-MAP-Y) *
               DELTA-DIST-Y
           ELSE
               COMPUTE SIDE-DIST-Y = (RAY-MAP-Y + 1 - PLAYER-Y) *
               DELTA-DIST-Y
           END-IF.

       *> Verifie si le rayon a touché un mur ou une limite de la map
       CHECK-IF-WALL.
	       *> Check si hors limites de la map
           IF RAY-MAP-X < 0 OR RAY-MAP-X > 9 OR
               RAY-MAP-Y < 0 OR RAY-MAP-Y > 8
               MOVE 1 TO HIT-WALL
           ELSE
		   *> Check si c'est un mur dans la map
               IF MAP-ROW(RAY-MAP-Y + 1)(RAY-MAP-X + 1:1) = "1"
                   MOVE 1 TO HIT-WALL
               ELSE
                   MOVE 0 TO HIT-WALL
               END-IF
           END-IF.

       *> C'est la distance perpendiculaire entre le joueur et le mur.
       *> On ne prends pas la distance euclidienne car cela provoque du fish eye.
       CALCULATE-PERP-WALL-DISTANCE.
           IF HIT-WALL-ORIENTATION = 0
               COMPUTE PERP-WALL-DIST =
                   (RAY-MAP-X - PLAYER-X + (1 - STEP-X) / 2) / RAY-DIR-X
           ELSE
               IF RAY-DIR-Y NOT = 0
                   COMPUTE PERP-WALL-DIST =
                       (RAY-MAP-Y - PLAYER-Y + (1 - STEP-Y) / 2) /
                       RAY-DIR-Y
               ELSE
                   COMPUTE PERP-WALL-DIST =
                       (RAY-MAP-X - PLAYER-X + (1 - STEP-X) / 2) /
                       RAY-DIR-X
               END-IF
           END-IF.

       CAST-RAY.
           MOVE 0 TO HIT-WALL
           PERFORM INITIALIZE-RAY-DIRECTION.
           PERFORM INITIALIZE-DELTA-DISTANCES.
           PERFORM INITIALIZE-STEP.
           PERFORM INITIALIZE-RAY-MAP.
           PERFORM INITIALIZE-SIDE-DISTANCES.

           *> Algo DDA : permet de calculer la distance entre
           *> le rayon tiré à partir du joueur et le mur touché.
           PERFORM UNTIL HIT-WALL = 1
               IF SIDE-DIST-X < SIDE-DIST-Y
                   ADD DELTA-DIST-X TO SIDE-DIST-X
                   ADD STEP-X TO RAY-MAP-X
                   MOVE 0 TO HIT-WALL-ORIENTATION
               ELSE
                   ADD DELTA-DIST-Y TO SIDE-DIST-Y
                   ADD STEP-Y TO RAY-MAP-Y
                   MOVE 1 TO HIT-WALL-ORIENTATION
               END-IF
               PERFORM CHECK-IF-WALL
           END-PERFORM

           PERFORM CALCULATE-PERP-WALL-DISTANCE.

           *> Calcule la position exacte du hit sur le mur
           COMPUTE HIT-POSITION-X = PLAYER-X +
               (RAY-DIR-X * PERP-WALL-DIST)
           COMPUTE HIT-POSITION-Y = PLAYER-Y +
               (RAY-DIR-Y * PERP-WALL-DIST).

       *> Calcule la hauteur de la colonne basée sur la distance du mur
       CALCULATE-WALL-COLUMN-HEIGHT.
           COMPUTE WALL-COLUMN-HEIGHT = 300 / PERP-WALL-DIST.
       
       *> Limite la hauteur de la colonne entre 1 et 300 pixels.
       *> Cela garantit que la colonne reste toujours visible
       *> et ne sort jamais de l'ecran.
       CLAMP-WALL-COLUMN-HEIGHT.
           IF WALL-COLUMN-HEIGHT < 1
               MOVE 1 TO WALL-COLUMN-HEIGHT
           END-IF
           IF WALL-COLUMN-HEIGHT > 300
               MOVE 300 TO WALL-COLUMN-HEIGHT
           END-IF.

       *> Limite les coordonnées Y du mur entre 0 et 300
       CLAMP-WALL-Y-COORDINATES.
           *> Début du mur
           IF WALL-Y-START < 0
               MOVE 0 TO WALL-Y-START
           END-IF
           IF WALL-Y-START > 299
               MOVE 299 TO WALL-Y-START
           END-IF
           *> Fin du mur
           IF WALL-Y-END < 0
               MOVE 0 TO WALL-Y-END
           END-IF
           IF WALL-Y-END > 299
               MOVE 299 TO WALL-Y-END
           END-IF.

       *> Coordonnées verticales (Y) où le mur commence et finit à l'écran.
       CALCULATE-WALL-Y-COORDINATES.
           COMPUTE WALL-Y-START = (300 - WALL-COLUMN-HEIGHT) / 2
           COMPUTE WALL-Y-END = WALL-Y-START + WALL-COLUMN-HEIGHT
           PERFORM CLAMP-WALL-Y-COORDINATES.

       RENDER-FRAME.
           PERFORM FILL-FRAMEBUFFER
           PERFORM VARYING COLUMN-INDEX FROM 0 BY 1
               UNTIL COLUMN-INDEX > 399
               PERFORM CAST-RAY
               PERFORM CALCULATE-WALL-COLUMN-HEIGHT
               PERFORM CLAMP-WALL-COLUMN-HEIGHT
               PERFORM CALCULATE-WALL-Y-COORDINATES
               PERFORM CLAMP-WALL-Y-COORDINATES
               PERFORM DRAW-WALL-COLUMN
           END-PERFORM.

       TERM-RAW.
           MOVE SPACES TO STTY-RAW
           STRING STTY-RAW-CMD DELIMITED BY SIZE
               X"00" DELIMITED BY SIZE
               INTO STTY-RAW
           END-STRING
           CALL "system" USING STTY-RAW END-CALL.

       TERM-SANE.
           CALL "system" USING STTY-SANE END-CALL.

       POLL-INPUT.
           MOVE X"00" TO INPUT-KEY
           CALL "read" USING
               BY VALUE STDIN-FD
               BY REFERENCE INPUT-KEY
               BY VALUE 1
           RETURNING RRET
           END-CALL

           IF RRET <= 0
               EXIT PARAGRAPH
           END-IF

           EVALUATE INPUT-KEY
               WHEN "w"
                   PERFORM MOVE-PLAYER-FORWARD
               WHEN "s"
                   PERFORM MOVE-PLAYER-BACKWARD
               WHEN "a"
                   PERFORM MOVE-PLAYER-STRAFE-LEFT
               WHEN "d"
                   PERFORM MOVE-PLAYER-STRAFE-RIGHT
               WHEN "q"
                   PERFORM ROTATE-PLAYER-LEFT
               WHEN "e"
                   PERFORM ROTATE-PLAYER-RIGHT
               WHEN "x"
                   MOVE 1 TO QUIT-FLAG
           END-EVALUATE.

       MOVE-PLAYER-FORWARD.
           MOVE PLAYER-X TO OLD-PLAYER-X
           MOVE PLAYER-Y TO OLD-PLAYER-Y
           COMPUTE PLAYER-X = PLAYER-X + (PLAYER-DIR-X * 0.5)
           COMPUTE PLAYER-Y = PLAYER-Y + (PLAYER-DIR-Y * 0.5)
           PERFORM CHECK-WALL-COLLISION.

       MOVE-PLAYER-BACKWARD.
           MOVE PLAYER-X TO OLD-PLAYER-X
           MOVE PLAYER-Y TO OLD-PLAYER-Y
           COMPUTE PLAYER-X = PLAYER-X - (PLAYER-DIR-X * 0.5)
           COMPUTE PLAYER-Y = PLAYER-Y - (PLAYER-DIR-Y * 0.5)
           PERFORM CHECK-WALL-COLLISION.

       MOVE-PLAYER-STRAFE-LEFT.
           MOVE PLAYER-X TO OLD-PLAYER-X
           MOVE PLAYER-Y TO OLD-PLAYER-Y
           COMPUTE PLAYER-X = PLAYER-X + (PLAYER-DIR-Y * 0.5)
           COMPUTE PLAYER-Y = PLAYER-Y - (PLAYER-DIR-X * 0.5)
           PERFORM CHECK-WALL-COLLISION.

       MOVE-PLAYER-STRAFE-RIGHT.
           MOVE PLAYER-X TO OLD-PLAYER-X
           MOVE PLAYER-Y TO OLD-PLAYER-Y
           COMPUTE PLAYER-X = PLAYER-X - (PLAYER-DIR-Y * 0.5)
           COMPUTE PLAYER-Y = PLAYER-Y + (PLAYER-DIR-X * 0.5)
           PERFORM CHECK-WALL-COLLISION.

       ROTATE-PLAYER-LEFT.
           MOVE -0.1 TO ROT-ANGLE
           MOVE PLAYER-DIR-X TO OLD-DIR-X
           COMPUTE PLAYER-DIR-X =
               (PLAYER-DIR-X * FUNCTION COS(ROT-ANGLE))
               - (PLAYER-DIR-Y * FUNCTION SIN(ROT-ANGLE))
           COMPUTE PLAYER-DIR-Y =
               (OLD-DIR-X * FUNCTION SIN(ROT-ANGLE))
               + (PLAYER-DIR-Y * FUNCTION COS(ROT-ANGLE))

           MOVE PLAYER-PLANE-X TO OLD-PLANE-X
           COMPUTE PLAYER-PLANE-X =
               (PLAYER-PLANE-X * FUNCTION COS(ROT-ANGLE))
               - (PLAYER-PLANE-Y * FUNCTION SIN(ROT-ANGLE))
           COMPUTE PLAYER-PLANE-Y =
               (OLD-PLANE-X * FUNCTION SIN(ROT-ANGLE))
               + (PLAYER-PLANE-Y * FUNCTION COS(ROT-ANGLE)).

       ROTATE-PLAYER-RIGHT.
           MOVE 0.1 TO ROT-ANGLE
           MOVE PLAYER-DIR-X TO OLD-DIR-X
           COMPUTE PLAYER-DIR-X =
               (PLAYER-DIR-X * FUNCTION COS(ROT-ANGLE))
               - (PLAYER-DIR-Y * FUNCTION SIN(ROT-ANGLE))
           COMPUTE PLAYER-DIR-Y =
               (OLD-DIR-X * FUNCTION SIN(ROT-ANGLE))
               + (PLAYER-DIR-Y * FUNCTION COS(ROT-ANGLE))

           MOVE PLAYER-PLANE-X TO OLD-PLANE-X
           COMPUTE PLAYER-PLANE-X =
               (PLAYER-PLANE-X * FUNCTION COS(ROT-ANGLE))
               - (PLAYER-PLANE-Y * FUNCTION SIN(ROT-ANGLE))
           COMPUTE PLAYER-PLANE-Y =
               (OLD-PLANE-X * FUNCTION SIN(ROT-ANGLE))
               + (PLAYER-PLANE-Y * FUNCTION COS(ROT-ANGLE)).

       *> Calcule où lire le pixel dans la texture (TEX-U seulement).
       CALCULER-COORD-TEXTURE.
           IF HIT-WALL-ORIENTATION = 0
               COMPUTE TEX-FRAC = HIT-POSITION-Y -
                   FUNCTION INTEGER(HIT-POSITION-Y)
               COMPUTE TEX-U = TEX-FRAC * 256
           ELSE
               COMPUTE TEX-FRAC = HIT-POSITION-X -
                   FUNCTION INTEGER(HIT-POSITION-X)
               COMPUTE TEX-U = TEX-FRAC * 256
           END-IF

           *> CLAMP TEX-U entre 0-255
           IF TEX-U < 0
               MOVE 0 TO TEX-U
           END-IF
           IF TEX-U > 255
               MOVE 255 TO TEX-U
           END-IF.

       *> Détermine quelle texture utiliser basée sur la position du mur.
       CHARGER-TEXTURE-MUR.
           COMPUTE TEXTURE-ID = FUNCTION MOD(RAY-MAP-X + RAY-MAP-Y, 4).

       *> Dessine une colonne de mur texturée (optimisée).
       DRAW-WALL-COLUMN.
           PERFORM CALCULER-COORD-TEXTURE
           PERFORM CHARGER-TEXTURE-MUR

           *> Pré-calculer TEX-U * 3 (constant pour la colonne)
           COMPUTE TEX-INDEX = TEX-U * 3

           PERFORM VARYING Y FROM WALL-Y-START BY 1
               UNTIL Y > WALL-Y-END

               *> Calculer TEX-V
               COMPUTE TEX-V = (Y - WALL-Y-START)
                   / WALL-COLUMN-HEIGHT * 256

               *> Calculer PIXEL-INDEX dans la texture
               COMPUTE PIXEL-INDEX = (TEX-V * 256 * 3) + TEX-INDEX

               *> Lire le pixel de la texture
               EVALUATE TEXTURE-ID
                   WHEN 0
                       MOVE WALL-TEXTURE-BOB(PIXEL-INDEX:3)
                           TO PIXEL-RGB
                   WHEN 1
                       MOVE WALL-TEXTURE-WALL42(PIXEL-INDEX:3)
                           TO PIXEL-RGB
                   WHEN 2
                       MOVE WALL-TEXTURE-WALLC(PIXEL-INDEX:3)
                           TO PIXEL-RGB
                   WHEN 3
                       MOVE WALL-TEXTURE-WALLIBM(PIXEL-INDEX:3)
                           TO PIXEL-RGB
               END-EVALUATE

               *> Écrire PIXEL-RGB dans FRAMEBUFFER
               COMPUTE PIXEL-INDEX = (Y * 400 * 3) + (COLUMN-INDEX * 3) + 1
               MOVE PIXEL-RGB(1:1) TO FRAMEBUFFER(PIXEL-INDEX:1)
               MOVE PIXEL-RGB(2:1) TO FRAMEBUFFER(PIXEL-INDEX + 1:1)
               MOVE PIXEL-RGB(3:1) TO FRAMEBUFFER(PIXEL-INDEX + 2:1)
           END-PERFORM.

       CHECK-WALL-COLLISION.
           *> Limites simples de la pièce
           IF PLAYER-X < 1.5
               MOVE 1.5 TO PLAYER-X
           END-IF
           IF PLAYER-X > 9.5
               MOVE 9.5 TO PLAYER-X
           END-IF
           IF PLAYER-Y < 1.5
               MOVE 1.5 TO PLAYER-Y
           END-IF
           IF PLAYER-Y > 8.5
               MOVE 8.5 TO PLAYER-Y
           END-IF.

       LOAD-WALL-TEXTURES.
           PERFORM LOAD-BOB-TEXTURE.
           PERFORM LOAD-WALL42-TEXTURE.
           PERFORM LOAD-WALLC-TEXTURE.
           PERFORM LOAD-WALLIBM-TEXTURE.

       LOAD-BOB-TEXTURE.
           OPEN INPUT BOB-FILE.
           READ BOB-FILE
               NOT AT END
                   MOVE BOB-RECORD TO WALL-TEXTURE-BOB
               AT END
                   DISPLAY "Error reading bob.rgb"
           END-READ.
           CLOSE BOB-FILE.

       LOAD-WALL42-TEXTURE.
           OPEN INPUT WALL42-FILE.
           READ WALL42-FILE
               NOT AT END
                   MOVE WALL42-RECORD TO WALL-TEXTURE-WALL42
               AT END
                   DISPLAY "Error reading wall42.rgb"
           END-READ.
           CLOSE WALL42-FILE.

       LOAD-WALLC-TEXTURE.
           OPEN INPUT WALLC-FILE.
           READ WALLC-FILE
               NOT AT END
                   MOVE WALLC-RECORD TO WALL-TEXTURE-WALLC
               AT END
                   DISPLAY "Error reading wallc.rgb"
           END-READ.
           CLOSE WALLC-FILE.

       LOAD-WALLIBM-TEXTURE.
           OPEN INPUT WALLIBM-FILE.
           READ WALLIBM-FILE
               NOT AT END
                   MOVE WALLIBM-RECORD TO WALL-TEXTURE-WALLIBM
               AT END
                   DISPLAY "Error reading wallibm.rgb"
           END-READ.
           CLOSE WALLIBM-FILE.
