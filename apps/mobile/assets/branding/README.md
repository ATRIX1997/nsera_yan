# Icône de l’application (launcher)

- **`app_icon.png`** : copie utilisée pour la génération (source actuelle : `logo/nsera.png` à la racine du dépôt).
- Format conseillé : **carré 1024×1024 px**, fond **opaque** si possible (meilleur rendu sur les lanceurs).

Après modification du logo :

```bash
# Depuis la racine du monorepo (exemple)
copy ..\..\logo\nsera.png assets\branding\app_icon.png   # Windows
# ou équivalent : remplacer apps/mobile/assets/branding/app_icon.png

cd apps/mobile
dart run flutter_launcher_icons
```

La configuration est dans `pubspec.yaml` (`flutter_launcher_icons`).
