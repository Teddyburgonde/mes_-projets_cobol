# CUB3D - Raycasting Engine en COBOL

Un moteur de raycasting 3D implémenté en COBOL, inspiré du projet Cub3D de l'école 42. Naviguez dans un labyrinthe texturisé avec vue à la première personne.

## 🎮 Fonctionnalités

- **Raycasting 3D** avec algorithme DDA (Digital Differential Analyzer)
- **Textures sur les murs** (4 textures RGB 256x256)
- **Rendu en temps réel** (60 FPS)
- **Contrôles intuitifs** au clavier
- **Détection de collision** simple mais efficace

## 🕹️ Contrôles

| Touche | Action |
|--------|--------|
| **W** | Avancer |
| **S** | Reculer |
| **A** | Straf gauche |
| **D** | Straf droit |
| **Q** | Rotation gauche |
| **E** | Rotation droite |
| **X** | Quitter |

## 📋 Prérequis

- COBOL GnuCOBOL (`cobc`)
- FFmpeg avec ffplay pour l'affichage
- Bash pour le script de build

### Installation sur macOS

```bash
brew install gnucobol ffmpeg
```

### Installation sur Linux

```bash
sudo apt-get install gnucobol ffmpeg
```

## 🚀 Lancement


Compiler et lancer le jeu:

```bash
bash build.sh
```

Le jeu s'affichera dans une fenêtre ffplay. Appuyez sur les touches pour vous déplacer et explorer le labyrinthe.

## 📁 Fichiers du projet

```
.
├── cub3d.cob              # Programme principal COBOL
├── map.txt                # Carte du labyrinthe (12x10)
├── bob.rgb                # Texture 1 (256x256 RGB)
├── wall42.rgb             # Texture 2 (256x256 RGB)
├── wallc.rgb              # Texture 3 (256x256 RGB)
├── wallibm.rgb            # Texture 4 (256x256 RGB)
├── build.sh               # Script de compilation et lancement
└── README.md              # Ce fichier
```

## 🗺️ Format de la carte

La carte est définie dans `map.txt`:
- `1` = mur
- `0` = espace vide

Exemple (12x10):
```
111111111111
100000000001
100000000001
...
111111111111
```

## 🎨 Personnalisation

### Changer la carte
Éditez `map.txt` en gardant le format 12 colonnes × 10 lignes.

### Changer les couleurs du ciel/sol
Dans `cub3d.cob`, section `FILL-FRAMEBUFFER`:
- Couleur ciel: `X'46' X'82' X'B4'` (RGB en hex)
- Couleur sol: `X'3C' X'3C' X'3C'` (RGB en hex)

### Ajuster la vitesse
Dans les fonctions de mouvement (`MOVE-PLAYER-*`), changez `0.5` par une autre valeur.

## 🔧 Architecture

- **Raycasting**: Calcule une ligne de vision pour chaque colonne de l'écran
- **DDA Algorithm**: Traverse une grille pour déterminer quand le rayon touche un mur
- **Texture Mapping**: Lit les pixels des fichiers RGB en fonction des coordonnées du hit
- **Collision Detection**: Limite le mouvement du joueur aux coordonnées valides

## 📊 Performance

- Résolution: 400×300 pixels (PPM RGB)
- Framerate: 60 FPS (16ms par frame)
- Sortie: Stream PPM vers stdout → ffplay

