#!/bin/bash

# Script de déploiement pour VPS Debian
# Usage: ./deploy.sh [start|stop|restart|logs|ssl]

set -e

COMPOSE_FILE="docker-compose.prod.yml"
ENV_FILE=".env.production"

# Couleurs pour l'output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Fonction pour afficher les messages
log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Vérifier si le fichier .env existe
check_env() {
    if [ ! -f "$ENV_FILE" ]; then
        log_error "Le fichier $ENV_FILE n'existe pas!"
        log_info "Copiez .env.production.example vers .env.production et configurez-le."
        exit 1
    fi
}

# Charger les variables d'environnement
load_env() {
    if [ -f "$ENV_FILE" ]; then
        export $(grep -v '^#' $ENV_FILE | xargs)
    fi
}

# Démarrer les services
start() {
    log_info "Démarrage des services..."
    check_env
    docker compose -f $COMPOSE_FILE --env-file $ENV_FILE up -d --build
    log_info "Services démarrés avec succès!"
    log_info "Frontend: http://localhost"
    log_info "Backend: http://localhost/api"
}

# Arrêter les services
stop() {
    log_info "Arrêt des services..."
    docker compose -f $COMPOSE_FILE down
    log_info "Services arrêtés!"
}

# Redémarrer les services
restart() {
    log_info "Redémarrage des services..."
    stop
    start
}

# Afficher les logs
logs() {
    docker compose -f $COMPOSE_FILE logs -f "$@"
}

# Configurer SSL avec Let's Encrypt
setup_ssl() {
    log_info "Configuration de SSL avec Let's Encrypt..."
    check_env
    load_env
    
    if [ -z "$DOMAIN" ] || [ -z "$EMAIL" ]; then
        log_error "Les variables DOMAIN et EMAIL doivent être définies dans $ENV_FILE"
        exit 1
    fi
    
    log_info "Domaine: $DOMAIN"
    log_info "Email: $EMAIL"
    
    # Créer les répertoires nécessaires
    mkdir -p ./certbot/conf
    mkdir -p ./certbot/www
    
    # Obtenir le certificat
    docker compose -f $COMPOSE_FILE run --rm certbot certonly \
        --webroot \
        --webroot-path=/var/www/certbot \
        --email $EMAIL \
        --agree-tos \
        --no-eff-email \
        -d $DOMAIN \
        -d www.$DOMAIN
    
    log_info "Certificat SSL obtenu avec succès!"
    log_warn "N'oubliez pas de décommenter la section HTTPS dans nginx/nginx.conf"
    log_warn "et de remplacer 'votre-domaine.com' par votre domaine réel"
    log_info "Puis redémarrez nginx: docker compose -f $COMPOSE_FILE restart nginx"
}

# Sauvegarder la base de données
backup_db() {
    log_info "Sauvegarde de la base de données..."
    check_env
    load_env
    
    BACKUP_DIR="./backups"
    mkdir -p $BACKUP_DIR
    
    TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
    BACKUP_FILE="$BACKUP_DIR/db_backup_$TIMESTAMP.sql"
    
    docker compose -f $COMPOSE_FILE exec -T db pg_dump -U $POSTGRES_USER $POSTGRES_DB > $BACKUP_FILE
    
    log_info "Sauvegarde créée: $BACKUP_FILE"
}

# Restaurer la base de données
restore_db() {
    if [ -z "$1" ]; then
        log_error "Usage: ./deploy.sh restore <backup_file>"
        exit 1
    fi
    
    log_info "Restauration de la base de données depuis $1..."
    check_env
    load_env
    
    docker compose -f $COMPOSE_FILE exec -T db psql -U $POSTGRES_USER $POSTGRES_DB < $1
    
    log_info "Restauration terminée!"
}

# Afficher le statut des services
status() {
    docker compose -f $COMPOSE_FILE ps
}

# Nettoyer les ressources Docker
clean() {
    log_warn "Nettoyage des ressources Docker..."
    docker compose -f $COMPOSE_FILE down -v
    docker system prune -f
    log_info "Nettoyage terminé!"
}

# Menu principal
case "$1" in
    start)
        start
        ;;
    stop)
        stop
        ;;
    restart)
        restart
        ;;
    logs)
        shift
        logs "$@"
        ;;
    ssl)
        setup_ssl
        ;;
    backup)
        backup_db
        ;;
    restore)
        restore_db "$2"
        ;;
    status)
        status
        ;;
    clean)
        clean
        ;;
    *)
        echo "Usage: $0 {start|stop|restart|logs|ssl|backup|restore|status|clean}"
        echo ""
        echo "Commandes:"
        echo "  start    - Démarrer tous les services"
        echo "  stop     - Arrêter tous les services"
        echo "  restart  - Redémarrer tous les services"
        echo "  logs     - Afficher les logs (optionnel: nom du service)"
        echo "  ssl      - Configurer SSL avec Let's Encrypt"
        echo "  backup   - Sauvegarder la base de données"
        echo "  restore  - Restaurer la base de données depuis un fichier"
        echo "  status   - Afficher l'état des services"
        echo "  clean    - Nettoyer toutes les ressources Docker"
        exit 1
        ;;
esac

exit 0
