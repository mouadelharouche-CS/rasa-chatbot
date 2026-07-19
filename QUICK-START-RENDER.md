# 🎯 Déploiement Cloud Rapide - Exemple Render

Ce document montre un exemple complet de déploiement sur Render.

## 📝 Étape 1 : Préparation du repository Git

```bash
# Initialiser Git
git init
git add .
git commit -m "Initial commit: Rasa chatbot with cloud deployment"

# Ajouter votre repo GitHub
git remote add origin https://github.com/YOUR_USERNAME/rasa-chatbot.git
git branch -M main
git push -u origin main
```

## 🌐 Étape 2 : Créer un compte Render

1. Allez sur https://render.com
2. Cliquez sur "Sign Up"
3. Connectez-vous avec GitHub

## 🔗 Étape 3 : Connecter le repository

1. Sur Render, cliquez sur **Dashboard**
2. Cliquez sur **New +**
3. Sélectionnez **Web Service**
4. Cliquez sur **Connect a repository**
5. Sélectionnez votre repository `rasa-chatbot`

## ⚙️ Étape 4 : Configurer le service

### Configuration générale
- **Name** : `rasa-chatbot` (ou autre)
- **Environment** : `Docker`
- **Repository** : Déjà sélectionné
- **Branch** : `main`

### Configuration Docker
- **Dockerfile path** : `./Dockerfile.rasa`
- **Docker build context** : `.` (racine du projet)

### Instance type
- **Plan** : `Free` (pour tester) ou `Standard` (pour production)
- **Region** : Choisir le plus proche (ex: Frankfurt pour EU)

### Environment variables
Cliquez sur **Environment** et ajoutez :

| Variable | Valeur |
|----------|--------|
| `RASA_TELEMETRY_ENABLED` | `false` |
| `RASA_HOST` | `0.0.0.0` |
| `PORT` | `5005` |

## 🚀 Étape 5 : Déployer

1. Cliquez sur **Deploy**
2. Attendre le build (5-10 minutes)
3. Voir l'URL générée : `https://your-service-name.onrender.com:5005`

## 🧪 Étape 6 : Tester

### Tester l'API Rasa
```bash
curl -X POST https://your-service-name.onrender.com:5005/webhooks/rest/webhook \
  -H "Content-Type: application/json" \
  -d '{"sender":"test","message":"Bonjour"}'
```

### Réponse attendue
```json
[{"text":"Bonjour ! Comment puis-je vous aider aujourd'hui ?"}]
```

### Vérifier le statut
```bash
curl https://your-service-name.onrender.com:5005/status
```

## 🌐 Étape 7 : Ajouter une interface web

Pour avoir une interface web accessible, créez un deuxième service :

1. **New Web Service** dans Render
2. **Environment** : `Docker`
3. **Dockerfile path** : `./Dockerfile.web`
4. Exposer le port `80`

## 🔄 Étape 8 : Déployer automatiquement

À partir de maintenant, chaque push sur `main` redéploie automatiquement :

```bash
git add .
git commit -m "Update intents"
git push origin main
```

Render reconstruira et redéploiera automatiquement ! 🎉

## 📊 Monitoring sur Render

- **Logs** : Affichées en temps réel dans le dashboard
- **Health Check** : Vérifie que le service est actif
- **Metrics** : CPU, mémoire, requêtes

## 💾 Configurer une base de données (optionnel)

Si vous voulez une vraie BD :

1. Sur Render, cliquez **New +** → **PostgreSQL**
2. Donnez un nom (`rasa-db`)
3. Copier l'URL de connexion
4. Ajouter `DATABASE_URL` à vos variables d'environnement

## 🔐 HTTPS et domaine personnalisé

Render génère automatiquement un certificat SSL/TLS. Pour un domaine personnalisé :

1. Aller dans les **Settings** du service
2. **Custom Domain** → Ajouter votre domaine
3. Configurer les DNS records dans votre registrar

---

## ✅ Résumé

| Étape | Temps | Statut |
|-------|-------|--------|
| Préparer Git | 5 min | ✅ |
| Créer Render | 2 min | ✅ |
| Configurer service | 5 min | ✅ |
| Déployer | 10 min | ✅ |
| Tester | 5 min | ✅ |
| **Total** | **27 min** | **En production !** |

---

## 📞 Liens utiles

- Render Dashboard : https://dashboard.render.com
- Render Docs : https://render.com/docs
- Support : https://render.com/support

---

**Votre chatbot Rasa est maintenant en production sur Render ! 🎉**

Partagez l'URL avec vos utilisateurs pour qu'ils testent le chatbot !
