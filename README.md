# Mini-projet Cloud - Chatbot Rasa avec interface web

Ce projet fournit un chatbot Rasa complet, accompagné d'une interface web simple et d'une configuration Docker prête pour le déploiement cloud.

## 🎯 Fonctionnalités
- ✅ Chatbot Rasa avec intents de base en français
- ✅ Interface web responsive et simple
- ✅ API REST complète 
- ✅ Configuration Docker pour conteneurisation
- ✅ Prêt pour déploiement cloud (Render, Railway, Azure, Heroku)
- ✅ Health checks et monitoring

## 📁 Structure du projet
```
.
├── data/                  # Données NLU et stories Rasa
│   ├── nlu.yml          # Intentions et exemples
│   └── stories.yml      # Scenarios de conversation
├── actions/              # Actions personnalisées
├── models/              # Modèles entraînés
├── web/                 # Interface web (HTML/CSS/JS)
│   └── index.html
├── config.yml           # Configuration Rasa
├── domain.yml           # Domaine et réponses
├── requirements.txt     # Dépendances Python
├── Dockerfile.rasa      # Image Docker Rasa
├── Dockerfile.web       # Image Docker Web
├── docker-compose.yml   # Orchestration locale
├── render.yaml          # Configuration Render
├── railway.json         # Configuration Railway
├── azure-deploy.json    # Template Azure
├── Procfile             # Configuration Heroku
└── CLOUD-DEPLOYMENT.md  # Guide de déploiement
```

## 🚀 Démarrage local

### Avec Docker Compose (recommandé) :
```bash
docker compose up --build
```

### Sans Docker (avec Python 3.10) :
```bash
# Installer Rasa
pip install rasa

# Entraîner le modèle
rasa train --data data --config config.yml --domain domain.yml

# Lancer le serveur
rasa run --enable-api --cors "*" --port 5005

# Dans un autre terminal, lancer le web (port 8080)
python -m http.server 8080 --directory web
```

### Accès :
- **Interface web** : http://localhost:8080
- **API Rasa** : http://localhost:5005
- **Tester l'API** :
```bash
curl -X POST http://localhost:5005/webhooks/rest/webhook \
  -H "Content-Type: application/json" \
  -d '{"sender":"test","message":"Bonjour"}'
```

---

## ☁️ Déploiement Cloud

Le projet est configuré pour plusieurs plateformes cloud :

### **Render** (Recommandé) 🌟
1. Pousser le code sur GitHub
2. Connecter votre repo sur [render.com](https://render.com)
3. Déploiement automatique à chaque push

### **Railway**
```bash
npm install -g @railway/cli
railway login
railway up
```

### **Azure Container Apps**
```bash
az login
az group create --name rasa-group --location eastus
az deployment group create --resource-group rasa-group --template-file azure-deploy.json
```

### **Heroku**
```bash
heroku create rasa-chatbot
git push heroku main
heroku open
```

👉 **Guide complet** : Voir [CLOUD-DEPLOYMENT.md](CLOUD-DEPLOYMENT.md)

---

## 📊 Architecture

```
┌─────────────────────┐
│   Web Browser       │
│  http://8080        │
└──────────┬──────────┘
           │
           ▼
┌─────────────────────┐
│   Web Server        │
│    (Nginx)          │
│   http://8080       │
└──────────┬──────────┘
           │
           ▼
┌─────────────────────┐
│   API Rasa          │
│  http://5005        │
│  (NLU + Policies)   │
└─────────────────────┘
```

---

## 🔧 Configuration

### Variables d'environnement
```bash
RASA_PORT=5005
RASA_HOST=0.0.0.0
RASA_TELEMETRY_ENABLED=false
CORS_ORIGINS=*
```

### Ajouter vos intentions
Modifiez `data/nlu.yml` :
```yaml
- intent: votre_intention
  examples: |
    - exemple 1
    - exemple 2
```

Puis mettez à jour `domain.yml` et `data/stories.yml`.

Entraînez : `rasa train`

---

## 📝 Exemples de messages

Essayez ces messages avec le chatbot :
- "Bonjour" / "Salut"
- "Au revoir"
- "Aide" / "Que peux-tu faire ?"
- "Comment tu vas ?" / "Je vais bien"

---

## 🐛 Troubleshooting

| Problème | Solution |
|----------|----------|
| Le web ne voit pas l'API | Vérifier CORS et `--cors "*"` |
| Modèle non trouvé | Lancer `rasa train` |
| Port déjà utilisé | Changer le port ou tuer le processus |
| Erreur de compatibilité Python | Utiliser Python 3.9-3.10 |

---

## 📚 Documentation

- [Rasa Documentation](https://rasa.com/docs)
- [Docker Documentation](https://docs.docker.com)
- [Render Documentation](https://render.com/docs)
- [Railway Documentation](https://docs.railway.app)

---

## 📄 Licence

MIT License - Libre d'utilisation

## 👨‍💻 Contribution

Les contributions sont bienvenues ! N'hésitez pas à ouvrir une issue ou une pull request.

---

**Prêt à déployer ? 🚀**

Consultez [CLOUD-DEPLOYMENT.md](CLOUD-DEPLOYMENT.md) pour le guide complet !
