#!/bin/zsh
# Kopiert die aktuellen Dateien aus Final-Animationen hierher (ASCII-Namen)
# und baut KGUE-Animationen.zip neu. Danach: git add -A && git commit && git push
set -e
cd "${0:A:h}"
S="$HOME/Documents/RWTH_Module/Obsidian/Info-3-Tutor/Final-Animationen"
cp_() { mkdir -p "$(dirname "$2")"; cp "$S/$1" "$2"; }
cp_ "KGÜ-01/KGÜ-1_Shell-Film.html"                kgue-1/shell.html
cp_ "KGÜ-01/KGÜ-1_gcc-Film.html"                  kgue-1/gcc.html
cp_ "KGÜ-02/KGÜ-2_RAM.html"                       kgue-2/ram.html
cp_ "KGÜ-02/ram-chips.jpg"                        kgue-2/ram-chips.jpg
cp_ "KGÜ-02/ram-label.jpg"                        kgue-2/ram-label.jpg
cp_ "KGÜ-02/KGÜ-2_NASM.html"                      kgue-2/nasm.html
cp_ "KGÜ-02/KGÜ-2_Aufgaben.html"                  kgue-2/aufgaben.html
cp_ "KGÜ-03/KGÜ-3_Git-Grundlagen.html"            kgue-3/git.html
cp_ "KGÜ-03/KGÜ-3_Aufgabe-1.html"                 kgue-3/aufgabe-1.html
cp_ "KGÜ-03/KGÜ-3_Aufgabe-2.html"                 kgue-3/aufgabe-2.html
cp_ "KGÜ-03/KGÜ-3_Aufgabe-3.html"                 kgue-3/aufgabe-3.html
cp_ "KGÜ-04/KGÜ-4_Speicher-fuer-Programme.html"   kgue-4/speicher.html
cp_ "KGÜ-04/KGÜ-4_Allokationsstrategien.html"     kgue-4/aufgabe-3.html
cp_ "KGÜ-05/KGÜ-5_Scheduling-Film.html"           kgue-5/scheduling.html
cp_ "KGÜ-05/KGÜ-5_Aufgabe-1.html"                 kgue-5/aufgabe-1.html
cp_ "KGÜ-05/KGÜ-5_Aufgabe-2.html"                 kgue-5/aufgabe-2.html
cp_ "KGÜ-05/KGÜ-5_Aufgabe-3.html"                 kgue-5/aufgabe-3.html
cp_ "KGÜ-06/KGÜ-6_Threads.html"                   kgue-6/threads.html
cp_ "KGÜ-06/KGÜ-6_Race-Condition-Mutex.html"      kgue-6/mutex.html
cp_ "KGÜ-07/KGÜ-7_Semaphore.html"                 kgue-7/semaphore.html
cp_ "KGÜ-07/KGÜ-7_Deadlock.html"                  kgue-7/deadlock.html
cp_ "KGÜ-07/KGÜ-7_Aufgabe-1_Barriere.html"        kgue-7/aufgabe-1.html
cp_ "KGÜ-07/KGÜ-7_Aufgabe-3_Erzeuger-Verbraucher.html" kgue-7/aufgabe-3.html
cp_ "KGÜ-08/KGÜ-8_IPC-Shared-Memory.html"          kgue-8/shared-memory.html
cp_ "KGÜ-08/KGÜ-8_Aufgabe-4_Loesung-sauber-mit-mean.html" kgue-8/aufgabe-4.html
# interne Links auf die ASCII-Namen umbiegen; Stolperfallen-Seite ist (noch) nicht online
perl -pi -e 's{href="KGÜ-8_IPC-Shared-Memory\.html"}{href="shared-memory.html"}g; s{ ?<a href="KGÜ-8_Aufgabe-4_Stolperfallen\.html">[^<]*</a>}{}g' kgue-8/aufgabe-4.html
# Übungsaufgaben (alle Themen auf einer Seite), Quelle: Info-3-Tutor/Uebungsaufgaben
mkdir -p aufgaben
cp "$S/../Uebungsaufgaben/00-Alle-Themen.html" aufgaben/index.html
perl -0pi -e 's{</body>(?!.*</body>)}{<script src="../start/aufgaben.js"></script>\n<script src="../start/z.js" defer></script>\n</body>}s' aufgaben/index.html
# Besuchszähler in jede Seite einbauen (läuft nur online, nicht im Zip)
Z='<script src="../start/z.js" defer></script>'
for f in kgue-*/*.html; do
  grep -q 'start/z.js' "$f" && continue
  if grep -q '</body>' "$f"; then perl -0pi -e "s{</body>(?!.*</body>)}{$Z\n</body>}s" "$f"; else print -r -- "$Z" >> "$f"; fi
done
# Handy-Schicht + Zurück-Knopf (start/mobil.css + start/mobil.js) in jede Seite
for f in kgue-*/*.html; do
  grep -q 'start/mobil.js' "$f" || perl -0pi -e 's{(<meta name="viewport"[^>]*>)}{$1\n<link rel="stylesheet" href="../start/mobil.css">\n<script src="../start/mobil.js"></script>}' "$f"
  perl -0pi -e 's{s = Math\.max\(0\.5, Math\.min\(w / 1000, \(window\.innerHeight - 250\) / 380, 1\.6\)\)}{s = (window.__mScale && window.__mScale(w, 380)) || Math.max(0.5, Math.min(w / 1000, (window.innerHeight - 250) / 380, 1.6))}g; s{K = Math\.max\(0\.4, }{K = (window.__mScale && window.__mScale(w, 548)) || Math.max(0.4, }g' "$f"
  # KGÜ-6 Race-Condition-Bauart: fit() mit fester Höhe 400
  perl -0pi -e 's{const scale = Math\.min\(1, width / 1000, Math\.max\(\.25, \(innerHeight - 226\) / 400\)\);}{const scale = (window.__mScale && window.__mScale(width, 400)) || Math.min(1, width / 1000, Math.max(.25, (innerHeight - 226) / 400));}g' "$f"
  # KGÜ-6-Bauart (caption/controls, fit mit Teilhöhe H): Klassen für die Handy-Schicht + Hook in fit()
  perl -0pi -e 's{<div class="caption" }{<div class="caption cap" }g; s{<nav class="controls" }{<nav class="controls ctl" }g; s{const scale = Math\.max\(0, Math\.min\(box\.clientWidth / 1000, availableHeight / H\)\);}{const scale = (window.__mScale && window.__mScale(box.clientWidth, H)) || Math.max(0, Math.min(box.clientWidth / 1000, availableHeight / H));}g' "$f"
done
rm -f KGUE-Animationen.zip
T=$(mktemp -d); mkdir "$T/KGUE-Animationen"
cp -R index.html start kgue-* aufgaben "$T/KGUE-Animationen/"
(cd "$T" && zip -qr -X KGUE-Animationen.zip KGUE-Animationen -x '*.DS_Store')
mv "$T/KGUE-Animationen.zip" .
echo "fertig: $(ls kgue-*/*.html aufgaben/*.html | wc -l | tr -d ' ') Seiten, Zip $(du -h KGUE-Animationen.zip | cut -f1)"
