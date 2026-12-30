#!/usr/bin/env bash
# Compare chaque fichier de site/ avec le vrai site.
SITE="${1:-https://chess-start-cours.web.app}"
cd "$(dirname "$0")/site" || exit 1
faux=0
total=0
while read -r fichier; do
  total=$((total + 1))
  # Les fins de ligne de Windows et de Linux comptent comme identiques.
  ici=$(tr -d '\r' < "$fichier" | sha256sum)
  enligne=$(curl -fsS --retry 3 --max-time 30 "$SITE/${fichier#./}" | tr -d '\r' | sha256sum)
  if [ "$ici" != "$enligne" ]; then
    echo "✗ différent : $fichier"
    faux=$((faux + 1))
  fi
done < <(find . -type f | sort)
if [ "$total" -eq 0 ] || [ "$faux" -gt 0 ]; then
  echo "Le site en ligne n'est pas à jour ($faux fichier(s) sur $total)."
  exit 1
fi
echo "✓ Le site en ligne est à jour ($total fichiers vérifiés)."
