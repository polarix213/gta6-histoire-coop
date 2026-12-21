# Détails techniques

- `fichiers/mods/MenyooDX12.asi` : Menyoo DX12, tag `v4.3.2`, avec `changements.patch` (le mod n'ouvre plus de port sur la box). Dans `proxy` : `cargo build --release --no-default-features --features coop,proxy-asi`, puis `dxgi.dll` renommé.
- `rvas.json` et `names.json` : repris tels quels du zip officiel 4.3.2.
- Chargement de plugins coupé dans `menyooConfig.ini`.
- `installer.ps1` copie le dossier Vodka dans `VODKA-Coop` (sans sauvegardes, cache ni mods), avec ses propres réglages et un dossier `data` vide. Le cache des shaders est partagé. Relancer l'installateur met seulement le mod à jour.
- La connexion passe par les relais de Menyoo et n'est pas chiffrée.
- Windows Defender n'a rien trouvé le 20 décembre 2026. Le code a été relu de façon ciblée, pas ligne par ligne.