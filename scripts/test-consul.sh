#!/usr/bin/env bash
# Tests de validation de la migration Eureka -> Consul (Consul sur :8500)
set -u
echo "### 1. Services enregistres dans Consul"
curl -s http://localhost:8500/v1/catalog/services
echo; echo "### 2. Etat de sante (passing/warning/critical)"
curl -s http://localhost:8500/v1/health/state/any | python -c "import sys,json;[print(f\"{x['ServiceName'] or 'consul':18} {x['Status']}\") for x in json.load(sys.stdin)]"
echo; echo "### 3. Instances, adresse et port"
curl -s http://localhost:8500/v1/agent/services | python -c "import sys,json;[print(f\"{v['Service']:18} {v['Address']}:{v['Port']}\") for v in json.load(sys.stdin).values()]"
echo; echo "### 4. Sante Actuator de chaque service"
for p in 8081 8082 8888; do echo "port $p -> $(curl -s localhost:$p/actuator/health)"; done
echo; echo "### 5. Creation d'une voiture (SERVICE-CAR) liee au client 1"
curl -s -X POST localhost:8082/cars -H 'Content-Type: application/json' -d '{"brand":"Toyota","model":"Corolla","matricule":"A-123-BC","client_id":1}'
echo; echo; echo "### 6. GET client via la Gateway (decouverte par Consul)"
curl -s localhost:8888/SERVICE-CLIENT/api/client
echo; echo; echo "### 7. GET voiture : SERVICE-CAR -> Gateway -> SERVICE-CLIENT"
curl -s localhost:8082/api/car
echo
