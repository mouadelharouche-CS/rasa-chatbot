#!/bin/bash
# Script de déploiement cloud pour Rasa chatbot

echo "🚀 Chatbot Rasa - Cloud Deployment Helper"
echo "==========================================="
echo ""
echo "Choisissez votre plateforme de déploiement :"
echo "1) Render"
echo "2) Railway"
echo "3) Azure Container Apps"
echo "4) Heroku"
echo "5) Quitter"
echo ""

read -p "Entrez votre choix (1-5) : " choice

case $choice in
  1)
    echo ""
    echo "📋 Étapes pour Render :"
    echo "======================"
    echo "1. Assurez-vous que votre code est sur GitHub"
    echo "2. Allez sur https://render.com"
    echo "3. Connectez votre GitHub"
    echo "4. Créez un nouveau Web Service"
    echo "5. Sélectionnez ce repo"
    echo "6. Configuration :"
    echo "   - Build Command: ./build.sh"
    echo "   - Start Command: ./start.sh"
    echo ""
    echo "Variables d'environnement à ajouter :"
    echo "   - RASA_TELEMETRY_ENABLED=false"
    echo ""
    read -p "Appuyez sur Entrée quand prêt..."
    ;;
  2)
    echo ""
    echo "🚂 Déploiement Railway"
    echo "======================="
    command -v railway &> /dev/null || { echo "Railway CLI n'est pas installé. Installation..."; npm install -g @railway/cli; }
    railway login
    railway init
    railway up
    railway open
    ;;
  3)
    echo ""
    echo "☁️ Déploiement Azure"
    echo "===================="
    command -v az &> /dev/null || { echo "Azure CLI n'est pas installé."; exit 1; }
    az login
    read -p "Entrez le nom du resource group : " rg_name
    read -p "Entrez la location (eastus, westus, etc.) : " location
    az group create --name $rg_name --location $location
    az deployment group create --resource-group $rg_name --template-file azure-deploy.json
    echo ""
    echo "✅ Déploiement Azure terminé !"
    ;;
  4)
    echo ""
    echo "🦄 Déploiement Heroku"
    echo "====================="
    command -v heroku &> /dev/null || { echo "Heroku CLI n'est pas installé."; exit 1; }
    heroku login
    heroku create rasa-chatbot
    heroku config:set RASA_TELEMETRY_ENABLED=false
    git push heroku main
    heroku open
    ;;
  5)
    echo "Au revoir !"
    exit 0
    ;;
  *)
    echo "❌ Choix invalide"
    exit 1
    ;;
esac
