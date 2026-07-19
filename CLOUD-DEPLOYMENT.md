# 🚀 Guide de Déploiement Cloud - Chatbot Rasa

Ce guide vous montre comment déployer votre chatbot Rasa sur différentes plateformes cloud.

## 📋 Prérequis

- Git installé
- Un compte sur la plateforme cloud choisie
- Docker installé localement (optionnel mais recommandé)

## 🎯 Plateformes disponibles

| Plateforme | Difficulté | Coût | Documentation |
|------------|-----------|------|---------------|
| **Render** | ⭐ Très facile | Gratuit/5$ | [Guide Render](QUICK-START-RENDER.md) |
| **Railway** | ⭐ Facile | Gratuit/5$ | Section Railway ci-dessous |
| **Azure** | ⭐⭐ Moyen | Gratuit (free tier) | Section Azure ci-dessous |
| **Heroku** | ⭐⭐ Moyen | À éviter (fin de service) | Section Heroku ci-dessous |
| **Oracle Cloud** | ⭐⭐ Moyen | Gratuit (30j) + 85$/mois | [Guide Oracle](ORACLE-DEPLOYMENT.md) |
| **Kubernetes** | ⭐⭐⭐ Avancé | Variable | Section K8s ci-dessous |

---

## ☁️ Option 1 : Déploiement sur **Render** (Recommandé)

### Étapes :

1. **Pousser le code sur GitHub** :
   ```bash
   git init
   git add .
   git commit -m "Initial commit"
   git branch -M main
   git remote add origin https://github.com/YOUR_USERNAME/rasa-chatbot.git
   git push -u origin main
   ```

2. **Connecter sur Render** :
   - Allez sur [render.com](https://render.com)
   - Créez un compte et connectez votre GitHub
   - Cliquez sur **New** → **Web Service**
   - Sélectionnez votre repository
   - Configurer :
     - **Name** : `rasa-chatbot`
     - **Environment** : `Docker`
     - **Dockerfile path** : `./Dockerfile.rasa`
     - **Port** : `5005`

3. **Variables d'environnement** :
   Ajoutez sur Render :
   ```
   RASA_TELEMETRY_ENABLED=false
   RASA_HOST=0.0.0.0
   ```

4. **Déployer** :
   - Cliquez sur **Deploy**
   - Attendez 5-10 minutes (le premier déploiement peut être long)
   - Accédez à l'URL générée (ex: `https://rasa-chatbot.onrender.com`)

---

## ☁️ Option 2 : Déploiement sur **Railway** (Simple et rapide)

### Étapes :

1. **Installer Railway CLI** :
   ```bash
   npm install -g @railway/cli
   ```

2. **Se connecter et initialiser** :
   ```bash
   railway login
   railway init
   ```

3. **Déployer** :
   ```bash
   railway up
   ```

4. **Récupérer l'URL** :
   ```bash
   railway open
   ```

---

## ☁️ Option 3 : Déploiement sur **Azure Container Apps**

### Étapes :

1. **Installer Azure CLI** :
   ```bash
   # Windows
   choco install azure-cli
   # ou télécharger depuis https://aka.ms/azure-cli
   ```

2. **Se connecter** :
   ```bash
   az login
   ```

3. **Créer un resource group** :
   ```bash
   az group create --name rasa-group --location eastus
   ```

4. **Déployer les containers** :
   ```bash
   az deployment group create \
     --resource-group rasa-group \
     --template-file azure-deploy.json
   ```

5. **Accéder à l'application** :
   L'URL sera affichée dans la sortie (ex: `http://rasa-chatbot.eastus.azurecontainers.io:5005`)

---

## ☁️ Option 4 : Déploiement sur **Oracle Cloud Infrastructure** (Gratuit 30j + performant)

### Étapes rapides :

1. **Créer un compte Oracle Cloud** :
   - Allez sur https://www.oracle.com/cloud/free/
   - 30 jours gratuits + toujours gratuit (certains services)

2. **Installer OCI CLI** :
   ```bash
   pip install oci-cli
   oci setup config
   ```

3. **Configurer Docker pour OCIR (Oracle Container Registry)** :
   ```bash
   oci artifacts container repository create --display-name rasa-chatbot
   docker login -u '<TENANCY>/oracleidentitycloudservice/<EMAIL>' <REGION>.ocir.io
   ```

4. **Build et pousser l'image** :
   ```bash
   docker build -f Dockerfile.rasa -t rasa-chatbot:latest .
   docker tag rasa-chatbot:latest <REGION>.ocir.io/<TENANCY>/rasa-chatbot:latest
   docker push <REGION>.ocir.io/<TENANCY>/rasa-chatbot:latest
   ```

5. **Créer une instance Container Instances** :
   ```bash
   oci container-instances container-instance create \
     --display-name rasa-chatbot \
     --compartment-id <YOUR_COMPARTMENT_ID> \
     --containers '[{"imageUrl":"<REGION>.ocir.io/<TENANCY>/rasa-chatbot:latest"}]' \
     --shape CI.Standard.E4.Flex \
     --shape-config '{"ocpus":1,"memoryInGBs":4}'
   ```

6. **Accéder à l'application** :
   Récupérez l'IP publique et accédez à `http://<PUBLIC_IP>:5005`

👉 **Guide complet** : Voir [ORACLE-DEPLOYMENT.md](ORACLE-DEPLOYMENT.md)

---

## ☁️ Option 5 : Déploiement sur **Heroku** (Fin de vie prochaine)

### Étapes :

1. **Installer Heroku CLI** :
   ```bash
   choco install heroku-cli
   ```

2. **Se connecter** :
   ```bash
   heroku login
   heroku create rasa-chatbot
   ```

3. **Configurer buildpacks** :
   ```bash
   heroku buildpacks:set heroku/python
   heroku config:set RASA_TELEMETRY_ENABLED=false
   ```

4. **Déployer** :
   ```bash
   git push heroku main
   ```

5. **Accéder à l'application** :
   ```bash
   heroku open
   ```

---

## 📦 Déploiement avec Docker Hub + Kubernetes

### Étapes :

1. **Build et push l'image Docker** :
   ```bash
   docker build -f Dockerfile.rasa -t your-dockerhub/rasa-chatbot:latest .
   docker push your-dockerhub/rasa-chatbot:latest
   ```

2. **Déployer sur Kubernetes (Minikube/GKE/AKS)** :
   ```yaml
   apiVersion: apps/v1
   kind: Deployment
   metadata:
     name: rasa-chatbot
   spec:
     replicas: 2
     selector:
       matchLabels:
         app: rasa-chatbot
     template:
       metadata:
         labels:
           app: rasa-chatbot
       spec:
         containers:
         - name: rasa
           image: your-dockerhub/rasa-chatbot:latest
           ports:
           - containerPort: 5005
           env:
           - name: RASA_TELEMETRY_ENABLED
             value: "false"
   ```

---

## 🔒 Variables d'environnement essentielles

Configurez ces variables sur votre plateforme cloud :

```env
RASA_TELEMETRY_ENABLED=false
RASA_HOST=0.0.0.0
RASA_PORT=5005
CORS_ORIGINS=*
DATABASE_URL=postgresql://user:password@db:5432/rasa
```

---

## ✅ Tests après déploiement

### Tester l'API Rasa :
```bash
curl -X POST http://votre-url:5005/webhooks/rest/webhook \
  -H "Content-Type: application/json" \
  -d '{"sender":"test","message":"Bonjour"}'
```

### Réponse attendue :
```json
[{"text":"Bonjour ! Comment puis-je vous aider aujourd'hui ?"}]
```

---

## 🚨 Troubleshooting

### Le chatbot ne répond pas :
- Vérifiez les logs : `railway logs`, `render logs`, ou `heroku logs --tail`
- Assurez-vous que le modèle Rasa est entraîné
- Vérifiez les variables d'environnement

### Erreurs CORS :
- Assurez-vous que `CORS_ORIGINS=*` est défini
- Vérifiez l'en-tête CORS dans le Dockerfile.web

### Problèmes de mémoire :
- Augmentez la RAM allouée (512MB min, 1GB recommandé)
- Réduisez les epochs dans config.yml

---

## 📈 Optimisations pour la production

1. **Utiliser une vraie base de données** :
   ```bash
   # Au lieu de SQLite, utilisez PostgreSQL
   export DATABASE_URL=postgresql://user:password@host/rasa
   ```

2. **Ajouter un reverse proxy** :
   - Utilisez Nginx ou Traefik devant Rasa

3. **Monitorer les performances** :
   - Intégrez Prometheus, DataDog, ou NewRelic

4. **Scaling** :
   - Configurez l'auto-scaling sur votre plateforme cloud

---

## 🎯 Résumé des commandes rapides

### Render :
```bash
git push origin main  # Auto-déploie
```

### Railway :
```bash
railway up
railway open
```

### Azure :
```bash
az deployment group create --resource-group rasa-group --template-file azure-deploy.json
```

### Oracle Cloud :
```bash
# Configurer
oci setup config

# Build et push
docker build -f Dockerfile.rasa -t rasa-chatbot:latest .
docker tag rasa-chatbot:latest <REGION>.ocir.io/<TENANCY>/rasa-chatbot:latest
docker push <REGION>.ocir.io/<TENANCY>/rasa-chatbot:latest

# Déployer (voir ORACLE-DEPLOYMENT.md)
./scripts/deploy-oci.sh
```

### Heroku :
```bash
git push heroku main
heroku open
```

---

✅ **C'est fait !** Votre chatbot est maintenant en production sur le cloud ! 🎉
