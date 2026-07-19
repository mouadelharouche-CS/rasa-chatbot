# 🚀 Oracle Cloud - Déploiement Rapide

## 🎯 Pour débuter avec Oracle Cloud

Votre projet est maintenant prêt pour **Oracle Cloud Infrastructure (OCI)**. Voici les étapes simplifiées :

---

## ⚡ 5 minutes pour déployer

### 1️⃣ Créer un compte Oracle Cloud (gratuit)

```
👉 https://www.oracle.com/cloud/free/
- 30 jours gratuits
- Puis services "toujours gratuits"
```

### 2️⃣ Installer OCI CLI

```bash
# Windows (PowerShell)
pip install oci-cli

# Configuration
oci setup config
```

### 3️⃣ Pousser l'image Docker vers OCIR

```bash
# Build
docker build -f Dockerfile.rasa -t rasa-chatbot:latest .

# Login (remplacer les variables)
docker login -u 'TENANCY/oracleidentitycloudservice/EMAIL@example.com' REGION.ocir.io

# Push
docker tag rasa-chatbot:latest REGION.ocir.io/TENANCY/rasa-chatbot:latest
docker push REGION.ocir.io/TENANCY/rasa-chatbot:latest
```

### 4️⃣ Créer une instance Container

```bash
oci container-instances container-instance create \
  --display-name rasa-chatbot \
  --compartment-id YOUR_COMPARTMENT_ID \
  --containers '[{
    "imageUrl":"REGION.ocir.io/TENANCY/rasa-chatbot:latest",
    "displayName":"rasa"
  }]' \
  --shape CI.Standard.E4.Flex \
  --shape-config '{"ocpus":1,"memoryInGBs":4}'
```

### 5️⃣ Accéder à votre chatbot

```
http://<PUBLIC_IP>:5005/status
```

---

## 📚 Documentation complète

Pour un guide **détaillé étape par étape** : 

👉 **[ORACLE-DEPLOYMENT.md](ORACLE-DEPLOYMENT.md)**

Couvre :
- ✅ Configuration avancée
- ✅ Load Balancer
- ✅ Monitoring & Logging
- ✅ Base de données MySQL
- ✅ SSL/TLS avec API Gateway
- ✅ CI/CD avec GitHub Actions
- ✅ Troubleshooting

---

## 🔑 Variables essentielles

Créer un fichier `.env` :

```bash
# Oracle Cloud
OCI_COMPARTMENT_ID=ocid1.compartment.oc1.xxxxxxxxxxxx
OCI_AVAILABILITY_DOMAIN=uVid:eu-marseille-1-AD-1
OCI_REGION=eu-marseille-1

# Docker Registry
DOCKER_REGISTRY=eu-marseille-1.ocir.io
DOCKER_TENANCY=your-tenancy-name
DOCKER_EMAIL=your-email@example.com
DOCKER_REPO=rasa-chatbot

# Container
OCI_CONTAINER_INSTANCE_ID=ocid1.containerinstance.oc1.xxxx
```

---

## 🎁 Avantages Oracle Cloud pour ce projet

| Feature | Avantage |
|---------|----------|
| **Free Tier** | 30 jours gratuits + services toujours gratuits |
| **Compute** | Jusqu'à 4 x 1 CPU + 24GB RAM gratuits |
| **Storage** | 200GB de stockage objet gratuit |
| **Database** | 20GB Oracle Database gratuit |
| **Perf** | ⚡ Très rapide en EU (Marseille) |

---

## 🔄 Automatiser les déploiements

Voir `.github/workflows/deploy-oci.yml` pour un exemple GitHub Actions.

---

## 💰 Estimation des coûts

Après le free tier (gratuit 30j) :

```
Container Instances:   $10/mois
Load Balancer (opt):   $15/mois
Block Storage (50GB):  $10/mois
MySQL Database (opt):  $50/mois
─────────────────────────────
Total (avec DB):       ~$85/mois
Total (sans DB):       ~$35/mois
```

Plus d'infos : https://www.oracle.com/cloud/price/

---

## 🆘 Support

| Question | Ressource |
|----------|-----------|
| OCI CLI | `oci --help` |
| Container Instances | https://docs.oracle.com/iaas/container-instances/ |
| Community | https://community.oracle.com/cloudinfrastructure |
| Pricing | https://www.oracle.com/cloud/price/calculator/ |

---

## ✅ Vous êtes prêt !

1. ✅ Projet structure pour Oracle Cloud
2. ✅ Dockerfiles optimisés
3. ✅ Scripts de déploiement
4. ✅ Documentation complète
5. ✅ CI/CD workflows

**Commencez par** : [ORACLE-DEPLOYMENT.md](ORACLE-DEPLOYMENT.md)

---

**Bienvenue sur Oracle Cloud Infrastructure ! 🎉**
