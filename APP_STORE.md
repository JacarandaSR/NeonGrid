# Fiche App Store – Neon Grid

Textes prêts à copier dans App Store Connect. Limites Apple entre parenthèses.

## Informations générales

| Champ | Valeur |
|---|---|
| Nom (30) | **Neon Grid** — si déjà pris : *Neon Grid: Tap Reflex* |
| Bundle ID | `com.neongrid.game` |
| SKU | `NEONGRID001` |
| Langue principale | Français |
| Catégorie principale | Jeux › Arcade |
| Catégorie secondaire | Jeux › Action |
| Prix | Gratuit |
| URL de confidentialité | https://jacarandasr.github.io/NeonGrid/privacy.html |
| URL d'assistance | https://jacarandasr.github.io/NeonGrid/ |
| Copyright | 2026 Romain Méry *(à adapter au nom du compte développeur)* |

## Français (langue principale)

**Sous-titre (30)**
```
Réflexes néon, 60 niveaux
```

**Texte promotionnel (170)**
```
Touchez le vert, évitez le rouge, survivez aux motifs qui balaient la grille. Jusqu'où irez-vous avant que le chrono n'atteigne zéro ?
```

**Description (4000)**
```
Neon Grid est un jeu d'arcade nerveux où chaque seconde compte.

Touchez les tuiles vertes pour marquer, évitez les rouges qui coûtent une vie, et terminez 30 tuiles avant la fin du chrono de 60 secondes. Simple à comprendre, redoutable à maîtriser.

• 60 NIVEAUX DE PLUS EN PLUS INTENSES
La grille grandit tous les 10 niveaux, de 4×4 jusqu'à 10×10. Les rouges arrivent plus vite, et dès le niveau 5 des motifs rouges mobiles balaient le plateau : lignes, croix, diagonales, carrés…

• DES BONUS POUR RENVERSER LA PARTIE
Gel : arrête le chrono et les apparitions pendant 4 secondes.
Explosion : efface toutes les tuiles rouges.
Cœur : rend une vie (jusqu'à 5).
Mais attention à la tuile blanche : game over immédiat !

• MESUREZ VOS RÉFLEXES
Votre temps de réaction moyen est calculé à chaque partie. Battez vos records et grimpez dans votre top 5.

• JOUEZ À VOTRE RYTHME
Sauvegarde automatique, reprise de partie, saut direct aux grilles déjà atteintes, mode Croix pour changer de style.

• AMBIANCE NÉON
Couleurs lumineuses, musique, effets sonores et retours haptiques.

Disponible en français, anglais et espagnol. Gratuit avec publicités.
```

**Mots-clés (100, séparés par des virgules sans espace)**
```
réflexe,arcade,tap,grille,néon,rapidité,casual,tuiles,chrono,réaction,puzzle,concentration
```

**Nouveautés (version 1.0.0)**
```
Première version de Neon Grid !
```

## English

**Subtitle**
```
Neon reflexes, 60 levels
```

**Promotional text**
```
Tap the green, dodge the red, survive the patterns sweeping the grid. How far can you go before the clock hits zero?
```

**Description**
```
Neon Grid is a fast-paced arcade game where every second counts.

Tap green tiles to score, avoid red ones that cost a life, and clear 30 tiles before the 60-second timer runs out. Easy to learn, hard to master.

• 60 INCREASINGLY INTENSE LEVELS
The grid grows every 10 levels, from 4×4 up to 10×10. Reds come faster, and from level 5 moving red patterns sweep the board: lines, crosses, diagonals, squares…

• POWER-UPS TO TURN THE GAME AROUND
Freeze: stops the clock and spawns for 4 seconds.
Explosion: clears every red tile.
Heart: restores a life (up to 5).
But beware the white tile: instant game over!

• MEASURE YOUR REFLEXES
Your average reaction time is tracked every game. Beat your records and climb your top 5.

• PLAY AT YOUR OWN PACE
Auto-save, resume game, jump straight to grids you've reached, and Cross mode for a different look.

• NEON VIBES
Glowing colors, music, sound effects and haptic feedback.

Available in English, French and Spanish. Free with ads.
```

**Keywords**
```
reflex,arcade,tap,grid,neon,speed,casual,tiles,timer,reaction,brain,focus,quick
```

## Confidentialité de l'app (étiquettes « Nutrition »)

Réponse à « Collectez-vous des données ? » : **Oui** (via le SDK Google Mobile Ads).

| Type de donnée | Utilisation | Liée à l'identité | Suivi |
|---|---|---|---|
| Identifiants › Identifiant de l'appareil (IDFA) | Publicité tierce | Non | **Oui** |
| Données d'utilisation › Interactions avec le produit | Publicité tierce, Analyse | Non | **Oui** |
| Données d'utilisation › Données publicitaires | Publicité tierce | Non | **Oui** |
| Localisation › Localisation approximative | Publicité tierce | Non | **Oui** |
| Diagnostics › Données de plantage, Données de performances | Fonctionnalités de l'app | Non | Non |

Domaines de suivi : déclarés par le SDK Google (son propre privacy manifest).

## Classification par âge

Toutes les réponses à « Aucun », sauf :
- Publicités : **Oui** (publicités tierces).
- Contenu généré par les utilisateurs, achats intégrés, navigation web : Non.

Résultat attendu : **4+** (ou 9+ selon la grille actuelle d'Apple pour les apps avec pubs).

## Notes pour l'examen Apple

```
Neon Grid is a single-player arcade game. No account or login is required.
Ads are served by Google AdMob. In the EEA/UK a Google UMP consent form is shown on first launch, followed by the App Tracking Transparency prompt. Users can change their consent from "Privacy Settings" in the main menu (visible when required).
```

## Captures d'écran à fournir

- iPhone 6,9" (1320 × 2868 ou 1290 × 2796) : 3 à 10 captures — menu, partie 4×4, partie 10×10 avec motifs, fin de niveau, meilleurs scores.
- iPad 13" (2064 × 2752) : obligatoires car l'app est universelle (`TARGETED_DEVICE_FAMILY = 1,2`).
  Pour s'en passer, passer l'app en iPhone uniquement (`TARGETED_DEVICE_FAMILY: "1"` dans `project.yml`).
