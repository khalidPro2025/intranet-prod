#!/bin/bash
# ============================================================
# Déploiement automatique GitHub + SSH + création dépôt si absent
# ============================================================

set -e

# === Variables ===
GIT_USER="khalidPro2025"
REPO_NAME="devops-projects-lab"
BRANCH="main"
REMOTE_URL="git@github.com:${GIT_USER}/${REPO_NAME}.git"
SSH_KEY="$HOME/.ssh/id_ed25519"

# Pour la création automatique du dépôt via API GitHub
# ⚠️ Tu dois définir ton token GitHub dans la variable d'environnement GITHUB_TOKEN
if [ -z "$GITHUB_TOKEN" ]; then
    echo "[ERREUR] GITHUB_TOKEN non défini. Exporte-le avant :"
    echo "export GITHUB_TOKEN='ton_token_ici'"
    exit 1
fi

echo "[INIT] Déploiement GitHub : $REPO_NAME"

# === SSH ===
if [ ! -f "$SSH_KEY" ]; then
    echo "[SSH] Génération d'une clé SSH..."
    ssh-keygen -t ed25519 -C "${GIT_USER}@github.com" -f "$SSH_KEY" -N ""
fi

eval "$(ssh-agent -s)" >/dev/null
ssh-add "$SSH_KEY"

if ! ssh -T git@github.com 2>&1 | grep -qi "successfully authenticated"; then
    echo "[ERREUR] Clé SSH non enregistrée sur GitHub"
    cat "$SSH_KEY.pub"
    exit 1
fi

# === Création dépôt via API si absent ===
if ! curl -s -H "Authorization: token $GITHUB_TOKEN" \
        "https://api.github.com/repos/$GIT_USER/$REPO_NAME" | grep -q '"full_name"'; then
    echo "[API] Dépôt non trouvé → Création via API..."
    curl -s -X POST -H "Authorization: token $GITHUB_TOKEN" \
        -d "{\"name\": \"$REPO_NAME\", \"private\": false}" \
        https://api.github.com/user/repos
    echo "[API] Dépôt créé : $REPO_NAME"
else
    echo "[API] Dépôt déjà existant"
fi

# === Git init & remote ===
if [ ! -d ".git" ]; then
    git init
    git branch -M "$BRANCH"
fi

git remote remove origin 2>/dev/null || true
git remote add origin "$REMOTE_URL"

# === Commit & Push ===
git add .
if git diff-index --quiet HEAD --; then
    echo "[GIT] Aucun changement à commit"
else
    git commit -m "Import DevOps projects portfolio"
fi

git push -u origin "$BRANCH"

echo "✅ Import terminé : https://github.com/${GIT_USER}/${REPO_NAME}"
