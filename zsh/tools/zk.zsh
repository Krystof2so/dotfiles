###########################
# MISE À JOUR DE ZK       #
###########################

ZK_SRC="${ZK_SRC:-$HOME/Apps_ext/zk/zk/}"  # dossier du dépôt cloné

# Rien à faire si les sources ne sont pas là
[[ -d $ZK_SRC/.git ]] || return 0

echo "\n--- 📝 MISE A JOUR DE ZK ---"

for zk_dep in git make go; do
  if ! is_installed $zk_dep; then
    echo "⚠️  $zk_dep n'est pas installé : mise à jour de zk ignorée."
    return 1
  fi
done

# Sous-shell : le répertoire courant du terminal ne change pas
(
  cd "$ZK_SRC" || exit 1
  git switch -q main && git pull -q --ff-only || exit 1

  rev=$(git rev-parse HEAD)
  stamp=.git/zk-installed  # dernier commit compilé et installé

  if [[ -x $HOME/.local/bin/zk && -r $stamp && $(<$stamp) == $rev ]]; then
    echo "    ✅ zk déjà à jour."
    exit 0
  fi

  make build && install -Dm755 zk "$HOME/.local/bin/zk" || exit 1
  echo $rev >| $stamp
  echo "    ✅ zk mis à jour ($(git log -1 --format='%h du %cs'))."
) || echo "    ❌ Échec de la mise à jour de zk."
