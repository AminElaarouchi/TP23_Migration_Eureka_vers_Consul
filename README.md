# TP 23 — Migration de Eureka vers Consul

Ce projet reprend l’architecture Client / Voiture / Gateway de `ms_rest_template` et remplace Eureka comme registre de services par Consul. Le module `server_eureka` est conservé comme point de comparaison ; les trois applications migrées n’en dépendent plus.

## Architecture

| Composant | Port | Rôle |
| --- | ---: | --- |
| Consul | 8500 | Découverte et interface Web |
| SERVICE-CLIENT | 8081 | API des clients, préfixe `/api/client` |
| SERVICE-CAR | 8082 | API des voitures, préfixe `/api/car` |
| SERVICE-GATEWAY | 8888 | Routage dynamique par nom de service |
| MySQL | 3309 | Base locale des services Client et Car |

La Gateway expose les routes découvertes par Consul sous `/{serviceId}/**`. Par exemple, `/SERVICE-CLIENT/api/client` est routé vers le service Client. Le service Car utilise aussi ce chemin pour récupérer les données d’un client.

## Modifications réalisées

- Remplacement du client Eureka par `spring-cloud-starter-consul-discovery` dans Client, Car et Gateway.
- Activation de Spring Cloud Discovery et configuration de l’adresse de Consul (`localhost:8500`) et des health checks Actuator.
- Configuration des services Client et Car sur MySQL (`localhost:3309`).
- Ajout de Consul en mode développement et de MySQL 8 dans `docker-compose.yml`.
- Conservation du serveur Eureka source dans `server_eureka` pour comparer l’ancienne configuration.

## Prérequis

- Java 17 ou plus récent
- Maven 3.8+
- Docker Desktop avec Docker Compose

## Démarrage

Depuis la racine du projet, lancer Consul et MySQL :

```powershell
docker compose up -d
```

Démarrer ensuite chacun des services dans un terminal distinct :

```powershell
cd client
.\mvnw.cmd spring-boot:run
```

```powershell
cd car
.\mvnw.cmd spring-boot:run
```

```powershell
cd gateway
.\mvnw.cmd spring-boot:run
```

Ouvrir [Consul](http://localhost:8500) et vérifier que `SERVICE-CLIENT`, `SERVICE-CAR` et `SERVICE-GATEWAY` sont enregistrés et en santé. Les services s’exécutent sur l’hôte tandis que Consul et MySQL tournent dans Docker ; leurs ports publiés restent donc accessibles sur `localhost`.

Pour arrêter l’infrastructure :

```powershell
docker compose down
```

Pour supprimer aussi les données MySQL persistées :

```powershell
docker compose down -v
```

## Vérification manuelle des endpoints

Quand les trois applications sont démarrées, ces URLs permettent de vérifier les services :

- [Santé de Client](http://localhost:8081/actuator/health)
- [Clients directs](http://localhost:8081/api/client)
- [Clients via la Gateway et Consul](http://localhost:8888/SERVICE-CLIENT/api/client)
- [Voitures directes](http://localhost:8082/api/car)
- [Interface Consul](http://localhost:8500)

Le script `scripts/test-consul.sh` automatise une partie de ces vérifications dans un environnement Bash avec `curl` et Python. Il peut créer une voiture pendant son exécution.

## Configuration Consul

Chaque application définit son nom et ses paramètres d’enregistrement dans `src/main/resources/application.yml`. Exemple pour Client :

```yaml
spring:
  application:
    name: SERVICE-CLIENT
  cloud:
    consul:
      host: localhost
      port: 8500
      discovery:
        service-name: SERVICE-CLIENT
        health-check-path: /actuator/health
```

L’URL de MySQL est `jdbc:mysql://localhost:3309/<base>?createDatabaseIfNotExist=true`. Le port hôte 3309 est redirigé vers le port 3306 du conteneur.

## Arborescence

```text
TP23_Migration_Eureka_vers_Consul/
├── car/                 # Service Voiture migré vers Consul
├── client/              # Service Client migré vers Consul
├── gateway/             # Gateway avec découverte dynamique
├── server_eureka/       # Ancien registre, conservé pour comparaison
├── scripts/test-consul.sh
└── docker-compose.yml   # Consul et MySQL
```
