# Sharkinux

Sharkinux je návrh Debianového live systému pro x86_64 s hybridním ISO pro BIOS/UEFI. Projekt používá live-build; sestavení a ověření ISO provádí GitHub Actions.

## Struktura

- `assets/` – zdrojové grafické podklady
- `auto/` – konfigurace live-build
- `config/package-lists/` – balíčky systému
- `config/includes.chroot/` – soubory instalované do systému
- `config/hooks/normal/` – sestavovací hooky
- `scripts/` – příprava assetů, build a QEMU test
- `.github/workflows/` – automatické sestavení ISO

## Vydání ISO přes GitHub

1. Vytvořte prázdné GitHub repository a v PowerShellu přejděte do složky projektu: `cd D:\sharkinux`.
2. Nahrajte zdrojové soubory příkazy níže. `.gitignore` vylučuje ISO včetně staženého Debian netinst obrazu.
3. Na GitHubu otevřete **Actions**, počkejte na úspěšný běh **Build Sharkinux ISO** a stáhněte artefakt `sharkinux-amd64-iso`.

```powershell
git init -b main
git add .
git commit -m "Initial Sharkinux build system"
git remote add origin https://github.com/<UZIVATEL>/<REPOSITAR>.git
git push -u origin main
```

ISO není součástí commitu; vzniká až v běhu workflow a je dostupné mezi jeho artefakty.
