# 🐳 Déploiement avec Docker Hub (Pas de build sur le VPS)

Cette méthode construit les images sur votre machine locale et les pousse vers Docker Hub. Le VPS télécharge ensuite les images pré-construites.

## ✅ Avantages

- Pas de build lourd sur le VPS
- Déploiement ultra-rapide (juste un pull)
- Images optimisées et compressées
- Possibilité de rollback facile

---

## 📋 Étapes

### 1️⃣ Créer un compte Docker Hub (si vous n'en avez pas)

1. Allez sur https://hub.docker.com/
2. Créez un compte gratuit
3. Notez votre username

---

### 2️⃣ Sur votre machine Windows - Build et Push

```powershell
# Se placer dans le projet
cd C:\Users\matfo\Documents\docker-template

# Option A: Utiliser le script (Git Bash ou WSL)
bash build-and-push.sh VOTRE_USERNAME_DOCKERHUB

# Option B: Build manuel avec PowerShell
# Backend
docker build -f back/Dockerfile.prod -t VOTRE_USERNAME/docker-template-backend:latest ./back
docker push VOTRE_USERNAME/docker-template-backend:latest

# Frontend (avec la variable d'environnement)
docker build -f front/Dockerfile.prod --build-arg REACT_APP_API_URL=http://78.138.58.79 -t VOTRE_USERNAME/docker-template-frontend:latest ./front
docker push VOTRE_USERNAME/docker-template-frontend:latest
```

**Note:** Remplacez `VOTRE_USERNAME` par votre username Docker Hub

---

### 3️⃣ Configurer le VPS

```bash
# Sur le VPS
cd /root/docker-template

# Éditer le fichier .env
nano .env
```

**Ajoutez ces lignes :**

```bash
# Votre username Docker Hub
DOCKER_USERNAME=VOTRE_USERNAME

# Version de l'image (latest par défaut)
VERSION=latest

# Autres variables...
POSTGRES_PASSWORD=VotreMotDePasse123!
POSTGRES_USER=postgres
POSTGRES_DB=template_db
```

---

### 4️⃣ Déployer sur le VPS

```bash
# Arrêter l'ancienne version si elle tourne
docker compose -f docker-compose.prod.yml down

# Démarrer avec les images Docker Hub (pas de build!)
docker compose -f docker-compose.prod.registry.yml up -d

# Vérifier
docker compose -f docker-compose.prod.registry.yml ps
```

---

### 5️⃣ Mise à jour de l'application

**Sur votre machine Windows :**

```powershell
# Faire vos modifications dans le code

# Rebuild et push (nouvelle version)
docker build -f back/Dockerfile.prod -t VOTRE_USERNAME/docker-template-backend:v2 ./back
docker push VOTRE_USERNAME/docker-template-backend:v2

docker build -f front/Dockerfile.prod --build-arg REACT_APP_API_URL=http://78.138.58.79 -t VOTRE_USERNAME/docker-template-frontend:v2 ./front
docker push VOTRE_USERNAME/docker-template-frontend:v2
```

**Sur le VPS :**

```bash
# Mettre à jour la version dans .env
nano .env
# Changez: VERSION=v2

# Pull et redémarrer
docker compose -f docker-compose.prod.registry.yml pull
docker compose -f docker-compose.prod.registry.yml up -d

# Ou en une ligne
docker compose -f docker-compose.prod.registry.yml up -d --pull always
```

---

## 🔄 Workflow complet

```powershell
# 1. Sur Windows - Développer et tester
cd C:\Users\matfo\Documents\docker-template
# ... faire vos modifications ...

# 2. Build local pour tester
docker compose up

# 3. Build production et push
docker build -f back/Dockerfile.prod -t matfrnr/docker-template-backend:latest ./back
docker build -f front/Dockerfile.prod --build-arg REACT_APP_API_URL=http://78.138.58.79 -t matfrnr/docker-template-frontend:latest ./front

docker push matfrnr/docker-template-backend:latest
docker push matfrnr/docker-template-frontend:latest

# 4. Sur le VPS - Mettre à jour
ssh root@78.138.58.79
cd /root/docker-template
docker compose -f docker-compose.prod.registry.yml pull
docker compose -f docker-compose.prod.registry.yml up -d
```

---

## 💡 Conseils

### Images privées (recommandé)

Si vous voulez que vos images soient privées, créez un repository privé sur Docker Hub et loggez-vous sur le VPS :

```bash
# Sur le VPS
docker login
# Entrez vos identifiants Docker Hub
```

### Rollback facile

```bash
# Retour à une version précédente
nano .env  # Changez VERSION=v1
docker compose -f docker-compose.prod.registry.yml up -d
```

### Nettoyage des anciennes images

```bash
# Sur le VPS
docker image prune -a
```

---

## 📊 Comparaison

| Méthode             | Build sur VPS      | Build local + Docker Hub |
| ------------------- | ------------------ | ------------------------ |
| Vitesse déploiement | ❌ Lent (5-10 min) | ✅ Rapide (30 sec)       |
| Ressources VPS      | ❌ Utilise CPU/RAM | ✅ Minimal               |
| Rollback            | ⚠️ Difficile       | ✅ Facile                |
| CI/CD               | ⚠️ Compliqué       | ✅ Intégration facile    |

---

Cette méthode est **idéale pour la production** ! 🚀
