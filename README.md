# 🚀 Docker Template - Full-Stack App

Template d'application full-stack (React + Express + PostgreSQL) avec CI/CD et déploiement VPS automatisé.

---

## 🛠️ Stack

- **Frontend:** React
- **Backend:** Express.js + Node.js
- **Base de données:** PostgreSQL 15
- **Reverse Proxy:** Nginx
- **CI/CD:** GitHub Actions
- **Déploiement:** Docker Hub → VPS Debian

---

## 🚀 Démarrage local

```bash
# Cloner le projet
git clone https://github.com/matfrnr/docker-template.git
cd docker-template

# Démarrer tous les services
docker compose up

# Accès
# Frontend: http://localhost:3000
# Backend: http://localhost:3001/api/health
```

---

## 🌐 Déploiement VPS

### Prérequis

- VPS Debian avec Docker installé
- Compte Docker Hub
- Variables d'environnement configurées dans `.env`

### Sur le VPS

```bash
# 1. Cloner
git clone https://github.com/matfrnr/docker-template.git
cd docker-template

# 2. Configurer
cp .env.production.example .env
nano .env  # Modifier DOCKER_USERNAME, POSTGRES_PASSWORD, REACT_APP_API_URL

# 3. Démarrer
docker compose -f docker-compose.prod.registry.yml up -d
```

---

## 📦 Build et Push vers Docker Hub

```bash
# Backend
docker build -f back/Dockerfile.prod -t VOTRE_USERNAME/docker-template-backend:latest ./back
docker push VOTRE_USERNAME/docker-template-backend:latest

# Frontend
docker build -f front/Dockerfile.prod --build-arg REACT_APP_API_URL=http://VOTRE_IP_VPS -t VOTRE_USERNAME/docker-template-frontend:latest ./front
docker push VOTRE_USERNAME/docker-template-frontend:latest
```

---

## 🔄 Mise à jour

```bash
# Sur Windows: rebuild et push
docker build -f back/Dockerfile.prod -t USERNAME/docker-template-backend:latest ./back
docker push USERNAME/docker-template-backend:latest

# Sur VPS: pull et redémarrer
cd docker-template
docker compose -f docker-compose.prod.registry.yml pull
docker compose -f docker-compose.prod.registry.yml up -d
```

## 🛠️ Commandes utiles

```bash
# Logs
docker compose -f docker-compose.prod.registry.yml logs -f

# Status
docker compose -f docker-compose.prod.registry.yml ps

# Redémarrer
docker compose -f docker-compose.prod.registry.yml restart

# Arrêter
docker compose -f docker-compose.prod.registry.yml down
```
