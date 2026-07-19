# ✅ Checklist de Préparation Cloud

## 📋 Avant le déploiement

### 1. Vérification du code
- [ ] Code versionnés sur Git
- [ ] README.md à jour
- [ ] .gitignore configuré
- [ ] Pas de secrets en dur (utilisez les variables d'environnement)
- [ ] requirements.txt à jour

### 2. Tests locaux
- [ ] `docker compose up --build` fonctionne
- [ ] L'API répond sur http://localhost:5005
- [ ] L'interface web fonctionne sur http://localhost:8080
- [ ] Les messages "Bonjour", "Au revoir" fonctionnent
- [ ] Les logs ne contiennent pas d'erreurs critiques

### 3. Configuration Docker
- [ ] Dockerfile.rasa présent et fonctionnel
- [ ] Dockerfile.web présent et fonctionnel
- [ ] .dockerignore créé (réduit la taille de l'image)
- [ ] Healthchecks configurés
- [ ] Variables d'environnement dans .env.example

### 4. Optimisation pour le cloud
- [ ] Modèle Rasa entraîné et sauvegardé dans `models/`
- [ ] `RASA_TELEMETRY_ENABLED=false` configuré
- [ ] Port 5005 exposé dans Dockerfile.rasa
- [ ] Port 80 exposé dans Dockerfile.web
- [ ] CORS activé (`--cors "*"`)

### 5. Documentation
- [ ] CLOUD-DEPLOYMENT.md créé
- [ ] README.md inclut les instructions de déploiement
- [ ] Docs de configuration pour chaque plateforme

---

## 🌍 Configuration par plateforme

### ☀️ Render
- [ ] Repository GitHub public
- [ ] render.yaml configuré
- [ ] Environment variables ajoutées
- [ ] Health check configuré

### 🚂 Railway
- [ ] railway.json présent
- [ ] Variables d'environnement définies
- [ ] Dockerfile.rasa référencé

### ☁️ Azure
- [ ] Azure CLI installé
- [ ] azure-deploy.json configuré
- [ ] Resource group créé
- [ ] Quotas de conteneur vérifiés

### 🦄 Heroku
- [ ] Procfile présent et configuré
- [ ] runtime.txt précise Python 3.10
- [ ] Heroku CLI installé
- [ ] `heroku create` exécuté

### 🐳 Docker Hub
- [ ] Compte Docker Hub créé
- [ ] Image built et testée : `docker build -t user/rasa-chatbot:latest .`
- [ ] Image poussée : `docker push user/rasa-chatbot:latest`
- [ ] README Docker Hub à jour

---

## 🔐 Sécurité

- [ ] Pas de mots de passe en dur
- [ ] Pas de clés API exposées
- [ ] Variables sensibles dans les secrets du cloud
- [ ] CORS limité en production (pas de `*`)
- [ ] HTTPS activé sur le domaine cloud
- [ ] Authentification API configurée (si nécessaire)

---

## 📊 Monitoring & Logs

- [ ] Logs configurés pour la plateforme cloud
- [ ] Health checks définis
- [ ] Endpoints de monitoring disponibles
- [ ] Alertes configurées
- [ ] Logs accessibles via la plateforme

---

## 💾 Base de données (pour la production)

- [ ] PostgreSQL configuré (si utilisé)
- [ ] Migrations database en place
- [ ] Backups configurés
- [ ] Connection pooling activé
- [ ] DATABASE_URL défini dans les secrets

---

## 🚀 Déploiement

Choisissez votre plateforme :

### Render
```bash
git push origin main  # Déploiement auto
```

### Railway
```bash
railway up
railway open
```

### Azure
```bash
az deployment group create --resource-group rasa-group --template-file azure-deploy.json
```

### Heroku
```bash
git push heroku main
```

---

## ✅ Post-déploiement

- [ ] Vérifier que l'URL cloud est accessible
- [ ] Tester l'API REST du chatbot
- [ ] Vérifier les logs pour les erreurs
- [ ] Tester l'interface web
- [ ] Vérifier les health checks
- [ ] Configurer un domaine personnalisé (optionnel)
- [ ] Mettre en place le monitoring

---

## 🔧 Dépannage courant

| Problème | Cause | Solution |
|----------|-------|----------|
| 502 Bad Gateway | Rasa ne démarre pas | Vérifier les logs |
| CORS bloqué | Configuration manquante | Ajouter `--cors "*"` |
| Modèle non trouvé | Training échoué | Relancer le build |
| Out of memory | Peu de RAM | Réduire epochs ou augmenter RAM |
| Slow startup | Premier déploiement | Normal, peut prendre 5-10 min |

---

## 📞 Support

- Render : https://render.com/docs
- Railway : https://docs.railway.app
- Azure : https://docs.microsoft.com/azure
- Heroku : https://devcenter.heroku.com
- Rasa : https://rasa.com/docs

---

**Vous êtes prêt pour le cloud ! 🎉**
