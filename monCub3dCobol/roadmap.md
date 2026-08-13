# ROADMAP CUB3D COBOL

## 1. Setup Initial ✅
- [✅] Charger la map
- [✅] Initialiser player (pos, dir, plane)
- [✅] Préparer framebuffer

## 2. Gestion Clavier ✅
- [✅] TERM-RAW/SANE
- [✅] POLL-INPUT (W/A/S/D/Q/E/X)
- [✅] Intégrer boucle principale

## 3. Logique Player ✅
- [✅] Déplacement (W/S)
- [✅] Strafing (A/D)
- [✅] Rotation (Q/E)
- [✅] Collision avec murs

## 4. Rendu Simple (Ciel/Sol) ✅
- [✅] Remplir framebuffer (bleu/marron)

## 5. Raycasting ✅
- [✅] CAST-RAY (DDA)
- [✅] Détecter face hit
- [✅] Calculer distance

## 6. Rendu Colonne (Gris) ✅
- [✅] Hauteur colonne
- [✅] Y-coordinates
- [✅] Boucle 400 colonnes

## 7. Textures sur Murs ⚠️

### 7.4 LIRE-PIXEL-TEXTURE
- [✅] Déclarer PIXEL-RGB (3 bytes)
- [✅] Créer paragraph LIRE-PIXEL-TEXTURE
  - [✅] Calculer PIXEL-INDEX = (TEX-V * 256 * 3) + (TEX-U * 3)
  - [✅] EVALUATE TEXTURE-ID (0-3)
  - [✅] Lire 3 bytes depuis la bonne texture
- [✅] Tester: afficher pixel en debug

### 7.5 Modifier DRAW-COLUMN pour Textures
- [✅] 7.5.1: Ajouter variables
  - [✅] TEX-V (coordonnée Y de texture)
  - [✅] TEX-U-FRAC (fraction pour TEX-U)
- [✅] 7.5.2: Avant la boucle DRAW-COLUMN
  - [✅] Appeler CALCULER-COORD-TEXTURE (tu as déjà?)
- [✅] 7.5.3: À l'intérieur boucle DRAW-COLUMN
  - [✅] Calculer TEX-V = (Y - WALL-Y-START) / WALL-COLUMN-HEIGHT * 256
  - [v] Appeler LIRE-PIXEL-TEXTURE
  - [✅] Au lieu de MOVE WALL-SHADE: MOVE PIXEL-RGB
- [✅] 7.5.4: Tester
  - [✅] Compiler et voir murs texturés

