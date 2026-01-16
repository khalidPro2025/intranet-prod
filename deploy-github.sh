#!/bin/bash
# ============================================================
# Script de déploiement automatique GitHub via SSH
# Projet  : intranet-prod
# Auteur  : Khalid Pro
# ============================================================

set -e

# === Variables ===
GIT_USER="khalidPro2025"
REPO_NAME="intranet-prod"
BRANCH="main"
REMOTE_URL="git@github.com:${GIT_USER}/${REPO_NAME}.git"
SSH_KEY="$HOME/.ssh/id_ed25519"
SSH_PUB="$HOME/.ssh/id_ed25519.pub"
SSH_EMAIL="${GIT_USER}@github.com"

echo ""
echo "[INIT] Déploiement automatique SSH de $REPO_NAME vers GitHub"
echo "================================================================"

# === Étape 1 : Vérification / création clé SSH ===
if [ ! -f "$SSH_KEY" ]; then
    echo "[SSH] Clé SSH inexistante. Création d'une nouvelle clé..."
    ssh-keygen -t ed25519 -C "$SSH_EMAIL" -f "$SSH_KEY" -N ""
    echo "[SSH] Clé créée. Copiez la clé publique sur GitHub :"
    cat "$SSH_PUB"
    echo "Lien : https://github.com/settings/keys"
    exit 1
else
    echo "[SSH] Clé SSH détectée : $SSH_KEY"
fi

# === Étape 2 : Chargement de la clé dans l'agent SSH ===
echo "[SSH] Démarrage de l'agent et ajout de la clé..."
eval "$(ssh-agent -s)" >/dev/null
ssh-add "$SSH_KEY"

# === Étape 3 : Test connexion SSH ===
echo "[SSH] Vérification connexion GitHub..."
if ssh -T git@github.com 2>&1 | grep -qi "successfully authenticated"; then
    echo "[SSH] Authentification GitHub OK ✅"
else
    echo "[ERREUR] Clé SSH non enregistrée sur GitHub !"
    cat "$SSH_PUB"
    exit 1
fi

# === Étape 4 : Initialisation du dépôt local si nécessaire ===
if [ ! -d ".git" ]; then
    echo "[GIT] Initialisation du dépôt Git local..."
    git init
    git branch -M "$BRANCH"
fi

# === Étape 5 : Configuration du remote ===
if git remote -v | grep -q "$REMOTE_URL"; then
    echo "[GIT] Remote déjà configuré."
else
    git remote remove origin 2>/dev/null || true
    git remote add origin "$REMOTE_URL"
    echo "[GIT] Remote configuré : $REMOTE_URL"
fi

# === Étape 6 : Ajout et commit des fichiers ===
echo "[GIT] Ajout des fichiers..."
git add .

if git diff-index --quiet HEAD --; then
    echo "[GIT] Aucun changement à commit."
else
    COMMIT_MSG="Deploy intranet-prod - $(date '+%Y-%m-%d %H:%M:%S')"
    echo "[GIT] Commit : $COMMIT_MSG"
    git commit -m "$COMMIT_MSG"
fi

# === Étape 7 : Push sur GitHub ===
echo "[GIT] Push vers GitHub..."
git push -u origin "$BRANCH"

echo ""
echo "================================================================"
echo "✅ Déploiement terminé avec succès !"
echo "URL GitHub : https://github.com/${GIT_USER}/${REPO_NAME}"
echo "Clé SSH utilisée : $(basename "$SSH_KEY")"
echo "Date : $(date)"
echo "================================================================"
