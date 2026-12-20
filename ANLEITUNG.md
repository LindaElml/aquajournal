# AquaJournal – Einrichtung

Dateien im Paket: `index_aqua.html`, `schema.sql`, `manifest.json`, `sw.js`, `icon.svg`, `icon-192.png`, `icon-512.png`, `ANLEITUNG.md`

---

## 1. Supabase: Projekt anlegen

1. Auf supabase.com einloggen → **New project**
   - Name: `aquajournal`
   - Region: **Central EU (Frankfurt)**
   - Datenbank-Passwort vergeben und sicher notieren (die App braucht es nicht)
2. Warten, bis das Projekt bereit ist (1–2 Minuten).

## 2. Supabase: Tabellen anlegen

1. Links **SQL Editor** → **New query**
2. Den kompletten Inhalt von `schema.sql` einfügen → **Run**
3. Es sollte „Success. No rows returned“ erscheinen.
4. Prüfen:
   - **Table Editor**: 8 Tabellen (tanks, organisms, entries, entry_organisms, photos, parameters, measurements, tasks)
   - **Storage**: ein Bucket `photos` (privat)

## 3. Supabase: Schlüssel in die App eintragen

1. **Project Settings → API Keys** (bzw. **Data API**)
2. Kopieren:
   - **Project URL**, z. B. `https://abcdefgh.supabase.co`
   - **anon public key** (beginnt mit `eyJ…`) **oder** den **Publishable key** (beginnt mit `sb_publishable_…`). Beide funktionieren.
   - ⚠️ Niemals den `service_role`- oder `secret`-Key nehmen.
3. `index_aqua.html` öffnen und ganz oben im `<script>`-Teil eintragen:

```js
const SUPABASE_URL = 'https://abcdefgh.supabase.co';
const SUPABASE_KEY = 'eyJ...';
```

Der anon/publishable-Key darf öffentlich im Code stehen. Die Daten sind über Row Level Security geschützt: Jeder Account sieht nur seine eigenen Einträge.

## 4. Supabase: Login einstellen

1. **Authentication → Sign In / Providers → Email**: aktiviert lassen.
2. Optional **Confirm email** ausschalten. Dann kann dein Partner sich ohne Bestätigungs-Mail direkt anmelden.
3. **Authentication → URL Configuration → Site URL**: die GitHub-Pages-Adresse aus Schritt 5 eintragen, z. B. `https://DEINNAME.github.io/aquajournal/index_aqua.html`

## 5. GitHub: Repo und Hosting

1. Auf github.com → **New repository**
   - Name: `aquajournal`
   - **Public** (GitHub Pages ist bei privaten Repos nur mit einem bezahlten Plan möglich)
2. Im neuen Repo **Add file → Upload files** → alle Dateien hineinziehen (mit der ausgefüllten `index_aqua.html`) → **Commit changes**
3. **Settings → Pages**
   - Source: **Deploy from a branch**
   - Branch: `main`, Ordner `/ (root)` → **Save**
4. Nach 1–2 Minuten ist die App erreichbar unter
   `https://DEINNAME.github.io/aquajournal/index_aqua.html`

Arbeitest du lieber per Terminal:

```bash
git init && git add . && git commit -m "AquaJournal v1"
git branch -M main
git remote add origin https://github.com/DEINNAME/aquajournal.git
git push -u origin main
```

## 6. Auf dem Handy installieren

1. Dein Partner öffnet die Adresse und tippt auf **Registrieren**.
2. Als App installieren:
   - **iPhone**: in Safari **Teilen → Zum Home-Bildschirm**
   - **Android**: in Chrome **⋮ → App installieren**
3. Erster Start: **Becken anlegen** (z. B. „Wohnzimmer“ und „Zuchtbecken“), danach im Reiter **Bestand** Fische und Pflanzen anlegen.

## 7. Registrierung schließen

Wenn dein Partner und dein Entwickler-Account angelegt sind:
**Authentication → Sign In / Providers → „Allow new users to sign up“ ausschalten.**
So kann sich niemand Fremdes registrieren.

## 8. Entwickler-Account und Updates

- Dein Entwickler-Account hat **eigene, getrennte Daten**. Dort kannst du gefahrlos testen.
- Die Daten deines Partners siehst du bei Bedarf im Supabase **Table Editor**.
- **Update einspielen:** geänderte `index_aqua.html` ins Repo hochladen (oder `git push`). Nach ca. 1 Minute ist die neue Version online. Die App lädt beim nächsten Öffnen automatisch die neue Version (bei Bedarf App einmal ganz schließen und neu öffnen).
- Bei größeren Änderungen in `sw.js` die Versionsnummer `aquajournal-v1` → `aquajournal-v2` erhöhen.
- Neue Tabellen oder Spalten immer zuerst im Supabase SQL Editor anlegen, dann die App hochladen.

## Funktionen in Version 1

- **To-do:** einmalige und wiederkehrende Aufgaben, Vorschläge mit einem Tipp übernehmen, beim Abhaken entsteht optional ein Protokolleintrag. Darüber steht die CO₂-Info (zuletzt aufgefüllt, Ø-Intervall, nächste Füllung).
- **Kalender:** Monatsansicht mit Punkten für Einträge und fällige Aufgaben, Tag antippen für Details.
- **Einträge:** Liste mit Suche und Filtern nach Kategorie, allen Fischen oder Pflanzen und einzelnen Profilen.
- **Galerie:** Fotos pro Becken als Zeitleiste nach Monaten, wahlweise nur Aquarienfotos (Kategorie „📸 Aquarienfoto“) oder alle Fotos. Vollbild mit Wischen, ▶ Zeitraffer (vom ältesten zum neuesten Foto) und ⇆ Vorher/Nachher-Vergleich mit Schieberegler. Beim Upload entstehen automatisch kleine Vorschaubilder, damit die Galerie auch mit vielen Fotos schnell lädt.
- **Bestand:** Profile für Fische, Pflanzen und Sonstiges mit Fotos und Notizen. Aus dem Profil lassen sich Einträge und Aufgaben anlegen, dazu gibt es Aufgaben-Ideen.
- **Werte:** Temperatur mit Verlaufsdiagramm und Sollbereich. Weitere Messgrößen kommen über „+ Messgröße“ dazu.
- **Futterstatistik:** 7, 30 oder 90 Tage, Häufigkeit pro Futter, Tag-für-Tag-Ansicht.
- **Becken-Auswahl** oben rechts filtert alle Ansichten.
- **Fotos** werden vor dem Upload verkleinert (spart Speicher im kostenlosen Plan).
