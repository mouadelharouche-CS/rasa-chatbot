# Oracle Cloud Deployment Script

Script pour déployer rapidement sur Oracle Cloud Infrastructure.

## Configuration requise

```bash
# 1. Installer OCI CLI
pip install oci-cli

# 2. Configurer les credentials
oci setup config

# 3. Définir les variables d'environnement
export OCI_COMPARTMENT_ID="ocid1.compartment.oc1...."
export OCI_REGION="eu-marseille-1"
export DOCKER_REGISTRY="${OCI_REGION}.ocir.io"
export DOCKER_TENANCY="your-tenancy"
export DOCKER_REPO="rasa-chatbot"
```

## Déploiement complet

```bash
#!/bin/bash

# Couleurs pour l'output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${YELLOW}=== Oracle Cloud Rasa Deployment ===${NC}"

# 1. Build l'image Docker
echo -e "${YELLOW}[1/5] Building Docker image...${NC}"
docker build -f Dockerfile.rasa -t rasa-chatbot:latest . || { echo -e "${RED}Build failed${NC}"; exit 1; }
echo -e "${GREEN}✓ Docker image built${NC}"

# 2. Se connecter à OCIR
echo -e "${YELLOW}[2/5] Logging in to OCIR...${NC}"
docker login -u "${DOCKER_TENANCY}/oracleidentitycloudservice/${OCI_EMAIL}" \
  "${DOCKER_REGISTRY}" --password-stdin < <(echo "${OCI_AUTH_TOKEN}") || \
  { echo -e "${RED}Login failed${NC}"; exit 1; }
echo -e "${GREEN}✓ Logged in to OCIR${NC}"

# 3. Tag l'image
echo -e "${YELLOW}[3/5] Tagging image...${NC}"
docker tag rasa-chatbot:latest \
  "${DOCKER_REGISTRY}/${DOCKER_TENANCY}/${DOCKER_REPO}:latest" || \
  { echo -e "${RED}Tagging failed${NC}"; exit 1; }
echo -e "${GREEN}✓ Image tagged${NC}"

# 4. Push l'image
echo -e "${YELLOW}[4/5] Pushing to OCIR...${NC}"
docker push "${DOCKER_REGISTRY}/${DOCKER_TENANCY}/${DOCKER_REPO}:latest" || \
  { echo -e "${RED}Push failed${NC}"; exit 1; }
echo -e "${GREEN}✓ Image pushed to OCIR${NC}"

# 5. Mettre à jour Container Instances
echo -e "${YELLOW}[5/5] Updating Container Instances...${NC}"
oci container-instances container-instance update \
  --container-instance-id "${OCI_CONTAINER_INSTANCE_ID}" \
  --containers "[{
    \"imageUrl\":\"${DOCKER_REGISTRY}/${DOCKER_TENANCY}/${DOCKER_REPO}:latest\",
    \"displayName\":\"rasa\",
    \"environmentVariables\":{
      \"RASA_TELEMETRY_ENABLED\":\"false\"
    }
  }]" || { echo -e "${RED}Update failed${NC}"; exit 1; }

echo -e "${GREEN}✓ Container instance updated${NC}"
echo -e "${GREEN}=== Deployment Complete ===${NC}"
echo -e "${YELLOW}Waiting for container to restart...${NC}"
sleep 30
echo -e "${GREEN}✓ Container should be running now${NC}"
```

Sauvegardez ce script dans `scripts/deploy-oci.sh` et rendez-le exécutable :

```bash
chmod +x scripts/deploy-oci.sh
./scripts/deploy-oci.sh
```
