# 🚀 Déploiement sur Oracle Cloud Infrastructure (OCI)

Guide complet pour déployer votre chatbot Rasa sur Oracle Cloud.

---

## 📋 Prérequis

- Compte Oracle Cloud (gratuit pendant 30 jours)
- CLI Oracle Cloud installé
- Docker installé localement
- Git installé

---

## 🔑 Étape 1 : Configuration initiale OCI

### 1.1 Créer un compte Oracle Cloud

1. Allez sur https://www.oracle.com/cloud/free/
2. Cliquez sur **Start for free**
3. Remplissez vos informations
4. Créez votre tenancy (organisation)
5. Configurez l'authentification 2FA

### 1.2 Installer Oracle Cloud CLI

**Sur Windows** :
```powershell
# Télécharger et installer
choco install oracle-cloud-cli
# ou via pip
pip install oci-cli
```

**Sur macOS** :
```bash
brew install oracle-cloud-cli
```

**Sur Linux** :
```bash
bash -c "$(curl -L https://raw.githubusercontent.com/oracle/oci-cli/master/scripts/install/install.sh)"
```

### 1.3 Configurer les credentials

```bash
oci setup config
```

Cela vous demandra :
- User OCID
- Tenancy OCID
- Region (ex: `eu-marseille-1` pour France)
- API key

---

## 🐳 Étape 2 : Préparer l'image Docker

### 2.1 Créer un Oracle Container Registry (OCIR)

```bash
# Se connecter à OCI
oci setup config

# Créer un repo dans OCIR
oci artifacts container repository create \
  --display-name rasa-chatbot \
  --is-public false \
  --compartment-id <YOUR_COMPARTMENT_ID>
```

### 2.2 Connecter à OCIR (Docker)

```bash
# Récupérer votre auth token
oci iam auth-token create --description "Docker login"

# Se connecter (remplacer <REGION> et <TENANCY>)
docker login -u '<TENANCY>/oracleidentitycloudservice/<EMAIL>' <REGION>.ocir.io

# Password : votre auth token
```

### 2.3 Builder et pousser l'image

```bash
# Build l'image
docker build -f Dockerfile.rasa -t rasa-chatbot:latest .

# Tagger avec OCIR
docker tag rasa-chatbot:latest <REGION>.ocir.io/<TENANCY>/rasa-chatbot:latest

# Pousser
docker push <REGION>.ocir.io/<TENANCY>/rasa-chatbot:latest
```

---

## ☁️ Étape 3 : Déployer sur Container Instances

### 3.1 Créer une instance de conteneur

```bash
oci container-instances container-instance create \
  --display-name rasa-chatbot \
  --compartment-id <YOUR_COMPARTMENT_ID> \
  --containers '[
    {
      "imageUrl":"<REGION>.ocir.io/<TENANCY>/rasa-chatbot:latest",
      "displayName":"rasa",
      "environmentVariables":{
        "RASA_TELEMETRY_ENABLED":"false",
        "RASA_HOST":"0.0.0.0",
        "RASA_PORT":"5005"
      },
      "volumeMounts":[
        {
          "mountPath":"/app/models",
          "volumeName":"models"
        }
      ]
    }
  ]' \
  --volumes '[
    {
      "name":"models",
      "volumeType":"FSSTD",
      "size":10
    }
  ]' \
  --shape CI.Standard.E4.Flex \
  --shape-config '{"ocpus":1,"memoryInGBs":4}' \
  --availability-domain <YOUR_AD>
```

### 3.2 Exposer les ports

```bash
# Créer une VCN (Virtual Cloud Network) si pas encore fait
oci network vcn create --cidr-block 10.0.0.0/16 --display-name rasa-vcn

# Créer un subnet
oci network subnet create \
  --vcn-id <VCN_ID> \
  --cidr-block 10.0.0.0/24 \
  --display-name rasa-subnet

# Créer un groupe de sécurité
oci network security-group create \
  --vcn-id <VCN_ID> \
  --display-name rasa-sg

# Ajouter des règles d'entrée
oci network security-group-rules add \
  --security-group-id <SG_ID> \
  --security-group-rules '[
    {
      "direction":"INGRESS",
      "protocol":"6",
      "source":"0.0.0.0/0",
      "tcpOptions":{"destinationPortRange":{"min":5005,"max":5005}}
    },
    {
      "direction":"INGRESS",
      "protocol":"6",
      "source":"0.0.0.0/0",
      "tcpOptions":{"destinationPortRange":{"min":80,"max":80}}
    },
    {
      "direction":"INGRESS",
      "protocol":"6",
      "source":"0.0.0.0/0",
      "tcpOptions":{"destinationPortRange":{"min":443,"max":443}}
    }
  ]'
```

### 3.3 Attacher au groupe de sécurité

```bash
oci container-instances container-instance update \
  --container-instance-id <INSTANCE_ID> \
  --network-security-group-ids '[<SG_ID>]'
```

---

## 🌐 Étape 4 : Configurer le Load Balancer (optionnel mais recommandé)

### 4.1 Créer un Load Balancer

```bash
oci nlb network-load-balancer create \
  --compartment-id <YOUR_COMPARTMENT_ID> \
  --display-name rasa-lb \
  --scheme INTERNET \
  --subnet-id <SUBNET_ID> \
  --is-private false
```

### 4.2 Ajouter un listener

```bash
oci nlb network-load-balancer-listener create \
  --network-load-balancer-id <LB_ID> \
  --default-backend-set-name rasa-backend \
  --port 443 \
  --protocol TLS \
  --ssl-configuration '{"certificateIds":["<CERTIFICATE_ID>"]}'
```

### 4.3 Ajouter un backend set

```bash
oci nlb network-load-balancer-backend-set create \
  --network-load-balancer-id <LB_ID> \
  --name rasa-backend \
  --health-checker '{"protocol":"HTTP","port":5005,"urlPath":"/status"}' \
  --policy FIVE_TUPLE_CONSISTENT_HASH \
  --backends '[
    {
      "ipAddress":"<CONTAINER_IP>",
      "port":5005,
      "weight":1
    }
  ]'
```

---

## 💾 Étape 5 : Stockage persistent avec Block Volume

### 5.1 Créer un volume persistant

```bash
oci bv volume create \
  --compartment-id <YOUR_COMPARTMENT_ID> \
  --availability-domain <YOUR_AD> \
  --display-name rasa-models \
  --size-in-gbs 50
```

### 5.2 Attacher au conteneur

```bash
oci compute volume-attachment attach \
  --instance-id <CONTAINER_ID> \
  --volume-id <VOLUME_ID> \
  --type iscsi
```

---

## 🗄️ Étape 6 : Base de données (optionnel)

### 6.1 Créer une instance MySQL

```bash
oci mysql db-system create \
  --display-name rasa-db \
  --compartment-id <YOUR_COMPARTMENT_ID> \
  --admin-username admin \
  --admin-password "<STRONG_PASSWORD>" \
  --db-name rasa \
  --shape-name "MySQL.VM.Standard.E4.1.1Core" \
  --subnet-id <SUBNET_ID> \
  --data-storage-size-in-gb 50
```

### 6.2 Utiliser avec Rasa

Ajouter à `endpoints.yml` :
```yaml
tracker_store:
  type: sql
  dialect: "mysql+pymysql"
  url: "mysql+pymysql://admin:password@<DB_IP>:3306/rasa"
  db: "rasa"
```

---

## 📊 Étape 7 : Monitoring & Logging

### 7.1 Activer les logs OCI

```bash
oci logging-search search-logs \
  --search-query "search \"container-instances/rasa-chatbot\""
```

### 7.2 Créer une alerte

```bash
oci monitoring alarm create \
  --compartment-id <YOUR_COMPARTMENT_ID> \
  --display-name "Rasa CPU High" \
  --metric-compartment-id <YOUR_COMPARTMENT_ID> \
  --namespace "oci_compute" \
  --query "Percentage{CpuUtilization}" \
  --severity CRITICAL \
  --threshold 80
```

### 7.3 Configuration CloudWatch (optionnel)

```bash
# Configurer les metrics personnalisées
oci monitoring metric-data post \
  --metric-data '{
    "metricName":"RasaRequests",
    "namespace":"CUSTOM",
    "value":100,
    "timestamp":"2026-07-19T12:00:00Z"
  }'
```

---

## 🔒 Étape 8 : SSL/TLS avec Oracle API Gateway

### 8.1 Créer une API Gateway

```bash
oci api-gateway gateway create \
  --compartment-id <YOUR_COMPARTMENT_ID> \
  --display-name rasa-api \
  --endpoint-type PUBLIC \
  --subnet-id <SUBNET_ID>
```

### 8.2 Ajouter un déploiement

```bash
oci api-gateway deployment create \
  --gateway-id <GATEWAY_ID> \
  --compartment-id <YOUR_COMPARTMENT_ID> \
  --display-name rasa-deployment \
  --path-prefix "/api" \
  --specification '{
    "swagger":"2.0",
    "info":{"title":"Rasa Chatbot API","version":"1.0.0"},
    "paths":{
      "/webhooks/rest/webhook":{
        "post":{
          "x-oracle-backend-type":"HTTP_BACKEND",
          "x-oracle-backend-url":"http://<CONTAINER_IP>:5005/webhooks/rest/webhook"
        }
      }
    }
  }'
```

---

## 🧪 Étape 9 : Tests & Validation

### 9.1 Obtenir l'IP publique

```bash
oci container-instances container-instance get \
  --container-instance-id <INSTANCE_ID> \
  --query 'data."containers[0]"."image-url"'
```

### 9.2 Tester l'API

```bash
# Récupérer l'IP publique d'abord
curl -X POST http://<PUBLIC_IP>:5005/webhooks/rest/webhook \
  -H "Content-Type: application/json" \
  -d '{"sender":"test","message":"Bonjour"}'
```

### 9.3 Tester le health check

```bash
curl http://<PUBLIC_IP>:5005/status
```

---

## 🔄 Étape 10 : CI/CD avec GitHub Actions

### 10.1 Créer le workflow

Fichier : `.github/workflows/deploy-oci.yml`

```yaml
name: Deploy to Oracle Cloud

on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      
      - name: Build Docker image
        run: docker build -f Dockerfile.rasa -t rasa-chatbot:latest .
      
      - name: Login to OCIR
        run: |
          docker login -u '${{ secrets.OCIR_USERNAME }}' \
            -p '${{ secrets.OCIR_TOKEN }}' \
            ${{ secrets.OCIR_REGION }}.ocir.io
      
      - name: Push to OCIR
        run: |
          docker tag rasa-chatbot:latest ${{ secrets.OCIR_REGION }}.ocir.io/${{ secrets.OCIR_TENANCY }}/rasa-chatbot:latest
          docker push ${{ secrets.OCIR_REGION }}.ocir.io/${{ secrets.OCIR_TENANCY }}/rasa-chatbot:latest
      
      - name: Deploy to Container Instances
        run: |
          # Script de déploiement personnalisé
          ./scripts/deploy-oci.sh
```

### 10.2 Ajouter les secrets GitHub

Dans votre repo GitHub :
- Settings → Secrets and variables → Actions
- Ajouter :
  - `OCIR_USERNAME`
  - `OCIR_TOKEN`
  - `OCIR_REGION`
  - `OCIR_TENANCY`
  - `OCI_COMPARTMENT_ID`

---

## 💰 Coûts estimés

| Service | Usage | Coût/mois |
|---------|-------|-----------|
| Container Instances | 1 CPU, 4GB RAM | $10 |
| Load Balancer | 100GB trafic | $15 |
| Block Storage | 50GB | $10 |
| MySQL | 1 core, 50GB | $50 |
| **Total** | | **~$85** |

*Note: Les 30 premiers jours sont gratuits avec le free tier Oracle Cloud.*

---

## 🛠️ Commandes utiles

```bash
# Lister les instances
oci container-instances container-instance list --compartment-id <ID>

# Voir les logs
oci compute-instance-agent plugins plugin-execution-history get \
  --instance-agent-command-execution-history-id <ID>

# Mettre à jour l'image
oci container-instances container-instance update \
  --container-instance-id <ID> \
  --containers '[{"imageUrl":"<NEW_IMAGE>"}]'

# Supprimer l'instance
oci container-instances container-instance delete \
  --container-instance-id <ID>

# Surveiller les ressources
oci monitoring metric-aggregation-data summarize-metrics \
  --compartment-id <ID> \
  --namespace "oci_compute"
```

---

## ✅ Checklist avant production

- [ ] Instance Container Instances créée
- [ ] Image Docker pushée dans OCIR
- [ ] Groupes de sécurité configurés (ports 5005, 80, 443 ouverts)
- [ ] Load Balancer configuré (optionnel)
- [ ] SSL/TLS activé via API Gateway
- [ ] Logs OCI activés
- [ ] Monitoring configuré
- [ ] Backups automatiques en place
- [ ] Tests API réussis
- [ ] Domaine personnalisé configuré (optionnel)

---

## 📞 Support & Ressources

- Oracle Cloud Console : https://cloud.oracle.com
- Oracle Cloud Docs : https://docs.oracle.com/cloud/
- Container Instances : https://docs.oracle.com/iaas/container-instances/home.htm
- OCI CLI Reference : https://docs.oracle.com/iaas/tools/oci-cli/latest/

---

**Votre chatbot Rasa est maintenant sur Oracle Cloud Infrastructure ! 🎉**

Pour des questions sur Oracle Cloud, consultez la communauté :
- https://oracle-cloud-infrastructure.slack.com
- https://community.oracle.com/cloudinfrastructure
