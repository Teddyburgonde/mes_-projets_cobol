# Simulateur bancaire COBOL + DB2

Application en terminal pour consulter des comptes, effectuer des virements et afficher leur historique.

## Technologies

- COBOL avec GnuCOBOL 3.2
- IBM DB2 LUW 12.1 dans Docker
- GixSQL 1.0.21dev pour le SQL embarqué dans COBOL
- unixODBC 2.3.14 et le pilote IBM DB2 ODBC/CLI macOS ARM64
- SQL et Make

## Captures

![Consultation d’un compte](screenshots/01-consultation.png)

![Virement réussi](screenshots/02-virement-reussi.png)

![Historique des virements](screenshots/03-historique.png)

## Installation et lancement

GnuCOBOL, GixSQL et le pilote ODBC doivent être installés et configurés. Les étapes sont dans la [roadmap](roadmap.md).

Depuis la racine du projet sur macOS :

```bash
make setup
```

Remplace ensuite `change_this_password` dans `.env` par le mot de passe DB2 local, puis démarre la base :

```bash
docker compose up -d
docker logs -f db2-banque
```

Attends que DB2 indique qu’il est prêt, puis arrête l’affichage des journaux avec `Ctrl+C`. Copie les scripts et ouvre le conteneur :

```bash
docker cp sql/. db2-banque:/tmp/
docker exec -it db2-banque bash
```

Dans le conteneur, crée les tables et les comptes de départ :

```bash
su - db2inst1
db2 connect to BANQUE
db2 -tvf /tmp/01-create-tables.sql
db2 -tvf /tmp/02-insert-data.sql
```

Quitte le conteneur, puis lance l’application depuis macOS :

```bash
make run
```

Le menu permet de consulter un compte, effectuer un virement ou afficher l’historique.

## Autres commandes

```bash
make        # compiler
make clean  # supprimer les fichiers générés
```

Le mot de passe reste dans `.env`, un fichier local ignoré par Git.
