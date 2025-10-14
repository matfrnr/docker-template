#!/bin/bash

# Script pour construire et pousser les images vers Docker Hub
# Usage: ./build-and-push.sh <votre-username-dockerhub>

set -e

DOCKER_USERNAME=${1:-matfrnr}
VERSION=${2:-latest}

echo "🏗️  Construction des images Docker..."

# Charger les variables d'environnement
if [ -f .env ]; then
    export $(grep -v '^#' .env | xargs)
fi

# Build du backend
echo "📦 Build du backend..."
docker build -f back/Dockerfile.prod -t ${DOCKER_USERNAME}/docker-template-backend:${VERSION} ./back

# Build du frontend avec la variable d'environnement
echo "📦 Build du frontend..."
docker build -f front/Dockerfile.prod \
    --build-arg REACT_APP_API_URL=${REACT_APP_API_URL} \
    -t ${DOCKER_USERNAME}/docker-template-frontend:${VERSION} ./front

echo "✅ Images construites avec succès!"

# Demander si on veut pusher
read -p "Voulez-vous pusher les images vers Docker Hub ? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]
then
    echo "🚀 Push des images vers Docker Hub..."
    
    # Login (si nécessaire)
    docker login
    
    # Push des images
    docker push ${DOCKER_USERNAME}/docker-template-backend:${VERSION}
    docker push ${DOCKER_USERNAME}/docker-template-frontend:${VERSION}
    
    echo "✅ Images pushées avec succès!"
    echo ""
    echo "Images disponibles:"
    echo "  - ${DOCKER_USERNAME}/docker-template-backend:${VERSION}"
    echo "  - ${DOCKER_USERNAME}/docker-template-frontend:${VERSION}"
fi
