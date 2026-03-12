MiniScript-Deploiement [Runbook]

#Ce document décrit les actions d’exploitation courantes pour le projet MiniScript-Deploiement.

---

1. Démarrage complet du service
Depuis la racine du projet :
```bash
cd scripts
./run_all.sh
```

Version sans couleurs (CI / logs) :
```bash
./run_all.sh --no-color
```
___

2. Vérification de l’état du service(Healthcheck):
```bash
cd scripts
./healthcheck.sh
```

#Résultat attendu:
#Conteneur miniscript_web présent
#HTTP 200 sur http://localhost:8080

___

3. Redémarrage du service
```bash
cd scripts
./rollback.sh
./deploy_stack.sh
```

___

4. Arrêt complet / rollback
```bash
cd scripts
./rollback.sh
```

___

5. Les logs sont stockés localement dans :
```bash
logs/
```

___

Commandes Docker utiles (diagnostic)
```bash
docker ps
docker logs miniscript_web
docker compose ps
```

___

Dépannage rapide
Le service ne répond pas ?

Vérifier les conteneurs :
```bash
docker ps
```
Vérifier les logs :
```bash
docker logs miniscript_web
```
Relancer :
```bash
./rollback.sh
./run_all.sh
```

___

#Notes
#Tous les scripts sont conçus pour être idempotents
#Le dossier logs/ n’est pas versionné (.gitignore)
#Le projet est prévu pour Debian 12
