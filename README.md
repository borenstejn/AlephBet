# Aleph - Application d'apprentissage de l'hebreu

Application iOS native pour apprendre a lire l'hebreu, concue pour les eleves de Talmud Torah.

## Fonctionnalites

### Modules d'apprentissage
- **Lettres (Otiyot)** : Les 22 lettres de l'alphabet hebreu, lettres finales et variantes
- **Voyelles (Nekudot)** : Kamatz, Patah, Tsere, Segol, Hirik, Holam, Kubutz, Shuruk, Shva et Hatafim
- **Syllabes** : Syllabes ouvertes et fermees
- **Mots** : Vocabulaire des prieres et mots courants

### Modes d'exercice
- **Flashcards** : Cartes retournables avec audio, dans les deux directions
- **Quiz (QCM)** : Questions a choix multiples avec feedback immediat
- **Tracage** : Pratique de l'ecriture des lettres (post-MVP)

### Systeme de progression
- Algorithme de repetition espacee (SM-2)
- 10 niveaux progressifs
- Systeme d'etoiles et de suivi

## Technologies

- **Langage** : Swift 5.9+
- **UI** : SwiftUI
- **Persistance** : SwiftData
- **Audio** : AVFoundation
- **Architecture** : MVVM
- **iOS minimum** : iOS 17.0

## Structure du projet

```
Aleph/
├── App/                    # Point d'entree de l'application
├── Models/                 # Modeles de donnees
├── ViewModels/             # ViewModels (MVVM)
├── Views/                  # Vues SwiftUI
│   ├── Home/              # Ecran d'accueil
│   ├── Flashcards/        # Mode flashcards
│   ├── Quiz/              # Mode quiz
│   ├── Progress/          # Tableau de progression
│   ├── Settings/          # Parametres
│   ├── Writing/           # Mode tracage (post-MVP)
│   └── Components/        # Composants reutilisables
├── Services/              # Services metier
├── Data/                  # Fichiers JSON de donnees
├── Extensions/            # Extensions Swift
└── Resources/             # Ressources (audio, assets)
```

## Installation

1. Cloner le depot
2. Ouvrir le projet dans Xcode 15+
3. Compiler et executer sur simulateur ou appareil iOS 17+

## Contenu des donnees

### Alphabet hebreu (27 caracteres)
- 22 lettres de base
- 5 lettres finales (sofit)
- Variantes avec dagesh (b/v, k/kh, p/f, sh/s)

### Voyelles (12 signes)
- Voyelles longues : Kamatz, Tsere, Holam, Shuruk
- Voyelles courtes : Patah, Segol, Hirik, Kubutz
- Ultra-courtes : Shva, Hataf Patah, Hataf Segol, Hataf Kamatz

### Mots (20 mots de base)
- Mots des prieres et benedictions
- Vocabulaire biblique courant

## License

MIT
