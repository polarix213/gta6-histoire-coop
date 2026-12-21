# GTA VI : mode histoire à plusieurs

Notre version de [Menyoo DX12](https://github.com/joeplenty/menyoo-dx12) 4.3.2, compilée depuis son code public. Elle ajoute la co-op en mode histoire (jusqu'à 4), chacun sur son PC.

> **Pas encore testé en jeu.** Aucun fichier du jeu n'est fourni : il te faut ta propre copie, en version **1.0.2.1**.

## Installer

1. Ferme le jeu et **fais une copie de tes sauvegardes**. Le mod peut les modifier.
2. Télécharge `GTA-VI-Histoire-Coop.zip` dans les [Releases](../../releases/latest) (pas « Source code »), puis dézippe-le.
3. Copie le dossier `mods` au bon endroit :
   - **PolarLVD** : dans le dossier `PolarLVD`, à côté de `PolarLVD Launcher.exe`. Pas encore PolarLVD ? [Il est ici](https://github.com/polarix213/PolarLVD/releases/latest).
   - **VODKA** : dans le dossier où se trouve `vodka.exe`.
4. Lance le jeu normalement et charge ta partie.

Tout le monde doit avoir **exactement cette version**.

**Sur VODKA**, F7 sert aussi à changer de vue si la vue à la première personne est activée. Si ça gêne, ouvre `mods\menyooStuff\menyooConfig.ini` et remplace `open_key = 118` par `open_key = 45` : le menu s'ouvre alors avec **Inser**.

## Jouer

- **L'hôte** : F7 → Online → Story Party Size = **4P Squad** (Duo bloque à 2) → Host Story Co-Op → envoie le code aux autres.
- **Les autres** : F7 → Online → Join by Code → colle le code. Rejoins en te baladant, **pas en pleine mission**.

À savoir :
- Seul l'hôte lance les missions, et la progression semble rester sur sa sauvegarde.
- Le premier qui rejoint joue le partenaire. Les autres suivent et aident.
- Une mission peut se désynchroniser ou se bloquer.
- Aucun port à ouvrir : la connexion passe par les relais de Menyoo.

## Sécurité

- **La connexion n'est pas chiffrée et les joueurs peuvent voir l'IP des autres.** Joue seulement avec des gens de confiance.
- Windows Defender n'a rien trouvé dans ce paquet le 20 décembre 2026. Si ton antivirus réagit quand même, **ne l'autorise pas et n'ajoute pas d'exclusion** : supprime le dossier et préviens-nous.
- N'utilise pas les fichiers du site officiel à la place : plusieurs antivirus les signalent.
- Le code a été relu de façon ciblée, pas ligne par ligne.

## Désinstaller

Supprime `mods\MenyooDX12.asi` et le dossier `mods\menyooStuff`.

## Ce qui change par rapport à Menyoo 4.3.2

- Le mod n'ouvre plus de port tout seul sur la box (`changements.patch`).
- Le chargement de plugins est coupé dans `menyooConfig.ini`.
- `rvas.json` et `names.json` viennent tels quels du zip officiel 4.3.2.

Pour recompiler : code de Menyoo au tag `v4.3.2`, applique `changements.patch`, puis dans `proxy` :

```
cargo build --release --no-default-features --features coop,proxy-asi
```

Le résultat `dxgi.dll` est renommé `MenyooDX12.asi`.

Tout le mérite revient à [joeplenty](https://github.com/joeplenty) et aux contributeurs de Menyoo DX12 (licence MIT, voir `LICENSE`). Projet non affilié à l'éditeur du jeu.