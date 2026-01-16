#!/bin/bash
# ============================================================
# Script de déploiement automatique GitHub + SSH
# Projet  : intranet-prod
# Auteur  : Khalid Pro
# ============================================================

set -e

# === Variables ===
GIT_USER="khalidPro2025"
REPO_NAME="intranet-prod"
BRANCH="main"
SSH_KEY_PATH="$HOME/.ssh/id_ed25519"
SSH_PUB_KEY="$HOME/.ssh/id_ed25519.pub"
SSH_EMAIL="${GIT_USER}@github.com"
REMOTE_URL="git@github.com:${GIT_USER}/${REPO_NAME}.git"

echo ""
echo "[INIT] Déploiement automatique de $REPO_NAME vers GitHub..."
echo "================================================================"

# === Étape 1 : Génération clé SSH si absente ===
if [ ! -f "$SSH_KEY_PATH" ]; then
    echo "[SSH] Création d'une nouvelle clé SSH..."
    ssh-keygen -t ed25519 -C "$SSH_EMAIL" -f "$SSH_KEY_PATH" -N ""
else
    echo "[SSH] Clé SSH existante détectée ($SSH_KEY_PATH)"
fi

# === Étape 2 : Démarrage de l'agent SSH ===
echo "[SSH] Chargement de la clé dans l'agent..."
eval "$(ssh-agent -s)" >/dev/null
ssh-add "$SSH_KEY_PATH"

# === Étape 3 : Test connexion SSH → GitHub ===
echo "[TEST] Vérification de la connexion SSH à GitHub..."
if ssh -T git@github.com 2>&1 | grep -qi "successfully authenticated"; then
    echo "[SSH] Authentification GitHub OK."
else
    echo "[SSH] Connexion échouée !"
    echo "👉 Copie cette clé publique dans GitHub :"
    cat "$SSH_PUB_KEY"
    exit 1
fi

# === Étape 4 : Vérifier que le dépôt existe ===
if ! ssh -T git@github.com 2>&1 | grep -q "$GIT_USER"; then
    echo "[ERROR] Vérifie que le dépôt $REPO_NAME existe sur GitHub."
    exit 1
fi

# === Étape 5 : Initialisation Git si nécessaire ===
if [ ! -d ".git" ]; then
    echo "[GIT] Initialisation du dépôt local..."
    git init
    git branch -M "$BRANCH"
fi

# === Étape 6 : Configuration remote ===
if git remote get-url origin &>/dev/null; then
    echo "[GIT] Remote déjà configuré : $(git remote get-url origin)"
else
    echo "[GIT] Ajout du remote : $REMOTE_URL"
    git remote add origin "$REMOTE_URL"
fi

# === Étape 7 : Ajout & commit des fichiers ===
git add .
if git rev-parse HEAD >/dev/null 2>&1; then
    if git diff-index --quiet HEAD --; then
        echo "[GIT] Aucun changement à commit."
    else
        COMMIT_MSG="Update intranet-prod - $(date '+%Y-%m-%d %H:%M:%S')"
        echo "[GIT] Commit : $COMMIT_MSG"
        git commit -m "$COMMIT_MSG"
    fi
else
    echo "[GIT] Premier commit initial..."
    git commit -m "Initial commit - intranet-prod"
fi

# === Étape 8 : Push vers GitHub ===
echo "[GIT] Push vers GitHub..."
git push -u origin "$BRANCH" --force

echo ""
echo "================================================================"
echo "Déploiement $REPO_NAME terminé avec succès."
echo "URL GitHub : https://github.com/${GIT_USER}/${REPO_NAME}"
echo "Clé SSH utilisée : $(basename "$SSH_KEY_PATH")"
echo "Date : $(date)"
echo "================================================================"
