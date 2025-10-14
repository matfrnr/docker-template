# 🚀 Guide de Déploiement sur VPS Debian

## Prérequis

- Un VPS Debian (10, 11 ou 12)
- Un nom de domaine pointant vers votre VPS (optionnel mais recommandé pour SSL)
- Accès SSH au serveur
- Au moins 2GB de RAM recommandés

## 📋 Installation sur le VPS

### 1. Installer Docker et Docker Compose

```bash
# Se connecter au VPS
ssh user@votre-ip-vps

# Mettre à jour le système
sudo apt update && sudo apt upgrade -y

# Installer Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo usermod -aG docker $USER

# Installer Docker Compose
sudo apt install docker-compose-plugin -y

# Déconnexion/reconnexion pour appliquer les changements de groupe
exit
ssh user@votre-ip-vps

# Vérifier l'installation
docker --version
docker compose version
```

### 2. Transférer les fichiers

**Option A: Avec Git (Recommandé)**

```bash
# Sur le VPS
git clone https://github.com/matfrnr/docker-template.git
cd docker-template
```

**Option B: Avec SCP depuis votre machine locale**

```powershell
# Sur votre machine Windows (PowerShell)
scp -r C:\Users\matfo\Documents\docker-template user@votre-ip-vps:/home/user/
```

### 3. Configuration

```bash
# Sur le VPS
cd docker-template

# Copier et éditer le fichier de configuration
cp .env.production.example .env.production
nano .env.production

# Configurez les variables suivantes:
# - POSTGRES_PASSWORD (utilisez un mot de passe fort!)
# - DOMAIN (votre nom de domaine)
# - EMAIL (pour Let's Encrypt)
# - REACT_APP_API_URL (URL de votre API)
```

### 4. Rendre le script exécutable

```bash
chmod +x deploy.sh
```

## 🎯 Déploiement

### Démarrage simple (sans SSL)

```bash
./deploy.sh start
```

L'application sera accessible sur `http://votre-ip-vps`

### Déploiement avec SSL (Let's Encrypt)

**Important:** Assurez-vous que votre domaine pointe vers votre VPS avant de continuer!

```bash
# 1. Démarrer les services
./deploy.sh start

# 2. Configurer SSL
./deploy.sh ssl

# 3. Éditer nginx.conf pour activer HTTPS
nano nginx/nginx.conf

# Décommentez la section "Configuration HTTPS"
# Remplacez "votre-domaine.com" par votre domaine réel
# Commentez ou supprimez la section temporaire sans SSL dans le serveur port 80

# 4. Redémarrer nginx
docker compose -f docker-compose.prod.yml restart nginx
```

Votre application sera maintenant accessible en HTTPS sur `https://votre-domaine.com`

## 🛠️ Commandes de gestion

```bash
# Démarrer les services
./deploy.sh start

# Arrêter les services
./deploy.sh stop

# Redémarrer les services
./deploy.sh restart

# Voir les logs
./deploy.sh logs                 # Tous les services
./deploy.sh logs backend         # Un service spécifique
./deploy.sh logs -f frontend     # Suivi en temps réel

# Voir le statut des services
./deploy.sh status

# Sauvegarder la base de données
./deploy.sh backup

# Restaurer la base de données
./deploy.sh restore backups/db_backup_20251014_120000.sql

# Nettoyer les ressources Docker
./deploy.sh clean
```

## 🔒 Sécurité

### Firewall (UFW)

```bash
# Installer UFW si nécessaire
sudo apt install ufw -y

# Configurer le firewall
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow ssh
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp

# Activer le firewall
sudo ufw enable

# Vérifier le statut
sudo ufw status
```

### Mot de passe PostgreSQL

Changez le mot de passe par défaut dans `.env.production`:

```bash
# Générer un mot de passe fort
openssl rand -base64 32
```

### Mises à jour automatiques

```bash
# Installer unattended-upgrades
sudo apt install unattended-upgrades -y
sudo dpkg-reconfigure -plow unattended-upgrades
```

## 📊 Monitoring

### Voir l'utilisation des ressources

```bash
# État des conteneurs
docker stats

# Espace disque
df -h

# Logs système
sudo journalctl -u docker -f
```

### Vérifier la santé des services

```bash
docker compose -f docker-compose.prod.yml ps
```

## 🔄 Mise à jour de l'application

```bash
# Avec Git
git pull origin master
./deploy.sh restart

# Ou rebuild complet
docker compose -f docker-compose.prod.yml up -d --build
```

## 🐛 Dépannage

### Les conteneurs ne démarrent pas

```bash
# Vérifier les logs
./deploy.sh logs

# Vérifier l'état
docker compose -f docker-compose.prod.yml ps
```

### Problème de connexion à la base de données

```bash
# Vérifier que PostgreSQL est en cours d'exécution
docker compose -f docker-compose.prod.yml exec db pg_isready -U postgres

# Voir les logs de la base de données
./deploy.sh logs db
```

### Certificat SSL ne se génère pas

1. Vérifiez que votre domaine pointe vers votre VPS
2. Vérifiez que les ports 80 et 443 sont ouverts
3. Vérifiez les logs certbot: `./deploy.sh logs certbot`

### Réinitialisation complète

```bash
# Attention: cela supprime toutes les données!
./deploy.sh stop
docker volume rm docker-template_postgres_data
./deploy.sh start
```

## 📝 Notes

- Les données PostgreSQL sont persistées dans un volume Docker
- Les certificats SSL sont automatiquement renouvelés tous les 12h
- Nginx redémarre automatiquement toutes les 6h pour recharger les certificats
- Les logs sont disponibles dans les conteneurs Docker

## 🆘 Support

En cas de problème:

1. Vérifiez les logs: `./deploy.sh logs`
2. Vérifiez l'état des services: `./deploy.sh status`
3. Consultez la documentation Docker et nginx
