# 🚀 Template Docker Full-Stack (Express/React/PostgreSQL)

Ce projet sert de template de base pour une architecture microservice avec Docker Compose.

## 🛠️ Technologies

* **Frontend:** React (port 3000)
* **Backend:** Express.js (port 3001)
* **Base de données:** PostgreSQL (port 5432)
* **Orchestration:** Docker Compose
* **CI:** GitHub Actions

## Démarrage (avec Docker)

1.  Assurez-vous que Docker et Docker Compose sont installés.
2.  À la racine du projet, lancez :
    ```bash
    docker compose up --build
    ```
3.  L'application sera disponible sur `http://localhost:3000`.

## Dépendances Locales

* Les variables d'environnement du backend sont dans `back/.env.example`. Copiez-le en `.env` pour le développement sans Docker.
* Les volumes sont mappés pour le développement : toute modification dans `back/` ou `front/` sera rechargée automatiquement.