# cloudhub221-IaC
Projet Terraform avec une entreprise fictive cloudhub221-IaC
# CloudHub221 Platform - Infrastructure as Code

![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.12-7B42BC?logo=terraform&logoColor=white)
![AWS Provider](https://img.shields.io/badge/AWS%20Provider-~%3E6.0-FF9900?logo=amazonaws&logoColor=white)
![Region](https://img.shields.io/badge/Region-us--east--1-232F3E?logo=amazonaws&logoColor=white)
![Backend](https://img.shields.io/badge/Backend-S3%20%2B%20use__lockfile-569A31?logo=amazons3&logoColor=white)
![Language](https://img.shields.io/badge/Language-HCL-844FBA)
![Workflow](https://img.shields.io/badge/Workflow-Ticket%20%E2%86%92%20Branch%20%E2%86%92%20PR-181717?logo=github)
![Status](https://img.shields.io/badge/Sprint-Termin%C3%A9-success)

Infrastructure AWS de l'entreprise fictive **CloudHub221**, entierement decrite en Terraform et construite ticket par ticket, comme dans une equipe Plateforme reelle : un ticket, une branche, une Pull Request, une revue, un merge.

Ce projet a ete realise dans le cadre de la preparation a la certification **HashiCorp Certified: Terraform Associate (004)**. Chaque ticket couvre un ou plusieurs objectifs de l'examen, avec une contrainte metier realiste (conformite, securite, FinOps, reprise d'existant).

---

## Sommaire

1. [Objectifs du projet](#objectifs-du-projet)
2. [Architecture](#architecture)
3. [Structure du depot](#structure-du-depot)
4. [Backlog du sprint](#backlog-du-sprint)
5. [Detail des tickets](#detail-des-tickets)
6. [Securite et bonnes pratiques DevSecOps](#securite-et-bonnes-pratiques-devsecops)
7. [Variables et outputs](#variables-et-outputs)
8. [Utilisation](#utilisation)
9. [Workflow Git](#workflow-git)
10. [Lecons apprises](#lecons-apprises)
11. [Evolutions prevues](#evolutions-prevues)
12. [Auteur](#auteur)

---

## Objectifs du projet

- Mettre en pratique **tous les domaines** de l'examen Terraform Associate 004 sur une vraie infrastructure AWS.
- Travailler avec un **workflow d'entreprise** : backlog de tickets, criteres d'acceptation, branches, Pull Requests, revue de code.
- Appliquer une approche **DevSecOps** : securite par defaut, aucune donnee sensible dans Git, protections contre les erreurs humaines.
- Savoir **faire evoluer** une infrastructure existante sans rien casser : refactoring, drift, import de ressources creees a la main.

---

## Architecture

```mermaid
flowchart TB
    subgraph Backend["Backend distant"]
        S3state[("Bucket S3 mmt-tfstate-distant<br/>state chiffre + use_lockfile")]
    end

    subgraph Root["Root module (cloudhub221-IaC)"]
        RID["random_id.suffixe_buckets"]
        DSEC["data aws_s3_bucket.bucket_secu<br/>+ postcondition region"]
    end

    subgraph Module["module.stockage_equipe (for_each : finance, marketing, logistique)"]
        B["aws_s3_bucket.this<br/>prevent_destroy + ignore_changes tags"]
        LC["aws_s3_bucket_lifecycle_configuration<br/>retention par equipe"]
        V["aws_s3_bucket_versioning<br/>Enabled / Suspended"]
        PAB["aws_s3_bucket_public_access_block<br/>4 blocages actifs"]
        POL["aws_s3_bucket_policy<br/>Deny si pas HTTPS"]
        CHK{{"check versioning_actif<br/>(warning)"}}
    end

    SECU[("Bucket securite<br/>cloudhub221-securite-logs-mmt<br/>cree manuellement")]

    Root -->|state| S3state
    RID --> Module
    DSEC -.lecture.-> SECU
    B --> LC
    B --> V
    B --> PAB
    PAB -->|depends_on| POL
    B --> POL
    V -.surveille.-> CHK
```

### Composants

| Composant | Role |
|---|---|
| **Backend S3** | State distant, chiffre (`encrypt = true`), verrouillage natif par fichier (`use_lockfile = true`, sans DynamoDB) |
| **Module `bucket-equipe`** | Un bucket par equipe, avec retention, versioning, blocage d'acces public et politique HTTPS-only |
| **Data source securite** | Lecture d'un bucket cree hors Terraform, avec verification de sa region par `postcondition` |
| **`random_id`** | Suffixe unique pour garantir des noms de buckets globalement uniques |
| **Default tags** | `Entreprise`, `GereParTerraform`, `Owner` appliques automatiquement a toutes les ressources |

---

## Structure du depot

```text
cloudhub221-IaC/
├── versions.tf          # required_version, required_providers, backend S3
├── main.tf              # provider, random_id, data source securite, appel du module
├── variables.tf         # equipes (validation), environnement, retention_jours
├── outputs.tf           # arn_bucket_securite, arns_par_equipe, retention_par_equipe
├── moved.tf             # historique de refactoring (TICKET-105)
├── .gitignore           # state, plans, tfvars, logs, fichiers de verrou
└── modules/
    └── bucket-equipe/
        ├── main.tf      # bucket, lifecycle, versioning, public access block, policy, check
        ├── variables.tf # nom, environnement, tags, retention_jours, versioning_actif
        └── outputs.tf   # informations exposees au root (ARN, retention...)
```

---

## Backlog du sprint

| Ticket | Sujet | Notions Terraform | Statut |
|---|---|---|---|
| TICKET-101 | Initialisation et backend distant | `terraform` block, contraintes `~>`, backend S3, `use_lockfile`, lock file | Termine |
| TICKET-102 | Un bucket par equipe | module local, `for_each`, `toset`, `join`, `merge`, outputs, encapsulation | Termine |
| TICKET-103 | Bucket de securite existant | `data` source, `lifecycle`, `postcondition`, `self` | Termine |
| TICKET-104 | Validation et retention | `validation`, `alltrue`, `contains`, expression `for`, `lookup`, dependance implicite | Termine |
| TICKET-105 | Renommage sans destruction | bloc `moved`, `terraform state list`, re-`init` apres renommage de module | Termine |
| TICKET-106 | Securisation des buckets | expression conditionnelle, `prevent_destroy`, limites du `lifecycle` | Termine |
| TICKET-107 | Cohabitation avec le FinOps | drift, `plan -refresh-only`, `ignore_changes` | Termine |
| TICKET-108 | HTTPS-only et surveillance | `aws_iam_policy_document`, `depends_on`, bloc `check` | Termine |
| TICKET-109 | Serveur web EC2 | `data aws_ami`, bloc `dynamic`, `templatefile`, IMDSv2, outputs calcules | Termine |
| TICKET-110 | Import d'une instance manuelle | bloc `import`, `-generate-config-out`, nettoyage de configuration generee | Termine |
| TICKET-111 | Nettoyage des ressources EC2 | suppression par le code, lecture d'un plan de destruction | Termine |

---

## Detail des tickets

### TICKET-101 - Initialisation et backend distant

- Contraintes de version : Terraform `>= 1.12`, provider AWS `~> 6.0`, provider random `~> 3.6.0`.
- State stocke dans S3, chiffre, avec verrouillage natif `use_lockfile` (DynamoDB n'est plus necessaire).
- `.gitignore` complet : aucun state, plan, fichier de variables ou log ne part dans Git.

### TICKET-102 - Un bucket par equipe

- Module local `bucket-equipe`, appele avec `for_each = toset(var.equipes)`.
- Nom construit avec `join("-", ["cloudhub221", equipe, environnement, suffixe])`.
- Tags fusionnes avec `merge()` ; le root ne lit que les **outputs** du module (encapsulation).

### TICKET-103 - Bucket de securite existant

- `data "aws_s3_bucket"` pour lire un bucket cree manuellement, sans le gerer.
- `postcondition` : `self.bucket_region == "us-east-1"`, sinon le plan s'arrete.
- Tests : bucket inexistant (erreur du provider, la postcondition n'est jamais evaluee) et mauvaise region (message de la postcondition).

### TICKET-104 - Validation et retention

- `validation` sur `equipes` : seules `finance`, `marketing`, `logistique`, `rh`, `it` sont acceptees, via `alltrue([for e in var.equipes : contains(..., e)])`.
- Retention par equipe avec `lookup(var.retention_jours, each.value, 30)` : une equipe absente de la map recoit 30 jours au lieu de provoquer une erreur.
- Validation `retention_jours >= 1` **dans le module**, pour proteger tout projet qui le reutilise.

### TICKET-105 - Renommage sans destruction

- Renommage du module (`bucket_equipe` vers `stockage_equipe`) et du `random_id`.
- Sans bloc `moved` : `7 to add, 7 to destroy` (perte des donnees et nouveaux ARN).
- Avec bloc `moved` : `0 to add, 0 to change, 0 to destroy`, ARN identiques.

### TICKET-106 - Securisation des buckets

- `aws_s3_bucket_public_access_block` avec les 4 blocages actifs.
- `aws_s3_bucket_versioning` pilote par `var.versioning_actif ? "Enabled" : "Suspended"`.
- `prevent_destroy = true` sur chaque bucket : un `terraform destroy` est refuse.
- Constat : le bloc `lifecycle` n'accepte pas de variables, et `prevent_destroy` ne protege ni d'une suppression dans la console, ni de la suppression du bloc dans le code.

### TICKET-107 - Cohabitation avec le FinOps

- Simulation d'un drift : tag `CentreDeCout` ajoute dans la console.
- `terraform plan` (compare au code, modifie AWS) et `terraform plan -refresh-only` (compare au state, ne modifie que le state).
- `ignore_changes = [tags]` : le tag FinOps est conserve. Limite identifiee : tous les changements de tags sont ignores, y compris ceux du code. Alternative recommandee : `ignore_tags` au niveau du provider AWS.

### TICKET-108 - HTTPS-only et surveillance

- Politique generee par `data "aws_iam_policy_document"` : `Deny` de `s3:*` pour tous si `aws:SecureTransport = false`, sur le bucket **et** ses objets (deux ARN).
- `depends_on` vers le blocage d'acces public, seule dependance qu'aucune reference ne permet de deduire.
- Bloc `check` : un warning si le versioning n'est pas `Enabled`, sans bloquer le deploiement.

### TICKET-109 - Serveur web EC2

- AMI Amazon Linux 2023 trouvee dynamiquement (`most_recent`, `owners = ["amazon"]`, filtre x86_64).
- Security group dont les regles entrantes sont generees par un bloc `dynamic` a partir d'une liste d'objets : HTTP public, SSH limite a une seule IP.
- `user_data` construit avec `templatefile` ; IMDSv2 impose (`http_tokens = "required"`, `hop_limit = 1`).
- Outputs `ip_publique_web` et `url_web` ; page verifiee dans le navigateur.

### TICKET-110 - Import d'une instance manuelle

- Instance creee a la main dans la console, puis reprise par un bloc `import` (et non la commande CLI).
- Configuration generee avec `terraform plan -generate-config-out`, puis nettoyee (attributs calcules, `tags_all`).
- Resultat : `1 to import`, puis application automatique des `default_tags`, preuve que l'instance est desormais geree.

### TICKET-111 - Nettoyage des ressources EC2

- Suppression du code des ressources EC2, puis lecture d'un plan de destruction limite a 3 ressources (2 instances et 1 security group), sans toucher aux buckets.
- Rappel : supprimer le code d'une ressource geree entraine sa destruction ; pour la conserver dans AWS, on utiliserait un bloc `removed` avec `destroy = false`.

---

## Securite et bonnes pratiques DevSecOps

| Pratique | Mise en oeuvre |
|---|---|
| Aucun secret dans Git | state, plans, `*.tfvars` et logs exclus par `.gitignore` ; adresse IP personnelle placee dans `terraform.tfvars` |
| State protege | backend S3 chiffre, verrouillage `use_lockfile` |
| Pas d'acces public aux donnees | `aws_s3_bucket_public_access_block` sur chaque bucket |
| Chiffrement en transit | politique de bucket refusant toute requete hors HTTPS |
| Protection contre la perte de donnees | versioning active, surveille par un bloc `check` |
| Protection contre les erreurs humaines | `prevent_destroy`, `validation` des entrees, revue de chaque PR |
| Durcissement EC2 | IMDSv2 obligatoire, SSH limite a une IP en `/32`, aucune paire de cles |
| Tracabilite | `default_tags` (`GereParTerraform`, `Owner`, `Entreprise`) sur toutes les ressources |
| Changements relus | `moved` et `import` sous forme de code, jamais `state mv` ni `terraform import` en CLI |

---

## Variables et outputs

### Variables du root

| Variable | Type | Defaut | Description |
|---|---|---|---|
| `equipes` | `list(string)` | `["finance", "marketing", "logistique"]` | Equipes deployees ; valeurs autorisees : finance, marketing, logistique, rh, it |
| `environnement` | `string` | `"dev"` | Environnement cible, utilise dans les noms et les tags |
| `retention_jours` | `map(number)` | `{ finance = 365, marketing = 90 }` | Duree de conservation par equipe ; 30 jours par defaut |

### Variables du module `bucket-equipe`

| Variable | Type | Defaut | Description |
|---|---|---|---|
| `nom` | `string` | requis | Nom du bucket |
| `environnement` | `string` | requis | Environnement, applique au tag `Environment` |
| `tags` | `map(string)` | `{}` | Tags supplementaires (ex. `Equipe`) |
| `retention_jours` | `number` | requis | Expiration des objets ; doit etre `>= 1` |
| `versioning_actif` | `bool` | `true` | Active ou suspend le versioning |

### Outputs du root

| Output | Description |
|---|---|
| `arn_bucket_securite` | ARN du bucket de securite (lu par data source) |
| `arns_par_equipe` | Map equipe vers ARN de son bucket |
| `retention_par_equipe` | Map equipe vers duree de retention en jours |

---

## Utilisation

### Prerequis

- Terraform `>= 1.12`
- Un compte AWS et des identifiants configures localement (jamais dans le code)
- Le bucket de state `mmt-tfstate-distant` et le bucket de securite existants

### Deploiement

```bash
terraform init
terraform fmt -recursive
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
terraform output
```

### Verifier l'absence de drift

```bash
terraform plan -refresh-only
```

### Remarque sur la destruction

Les buckets sont proteges par `prevent_destroy`. Un `terraform destroy` est volontairement bloque : demonter l'environnement exige une Pull Request dediee qui retire cette protection.

---

## Workflow Git

Chaque ticket suit le meme cycle :

```text
main ──► branche TICKET-XXX-sujet ──► commits ──► Pull Request ──► revue ──► merge ──► main
```

1. Partir d'un `main` propre : `git switch main`, `git pull`, `git status` (working tree clean).
2. Creer la branche : `git switch -c TICKET-XXX-sujet`.
3. Developper, puis verifier avec `fmt`, `validate` et `plan`.
4. Ouvrir une Pull Request contenant : le resume du plan, les tests realises, les reponses aux questions de comprehension, et `Closes #N` pour fermer l'issue associee.
5. Merger, puis revenir sur `main`.

---

## Lecons apprises

- **Lire le plan avant chaque apply** : les mots `destroy` et `must be replaced` imposent de s'arreter.
- **Le code decrit, le state relie, AWS execute** : supprimer le code d'une ressource geree, c'est demander sa destruction.
- **Une reference cree une dependance** : `depends_on` ne sert que lorsqu'aucune reference n'est possible.
- **Une reference ne s'ecrit jamais entre guillemets**, sauf dans une interpolation `"${...}"`.
- **Un module se protege lui-meme** : ses validations voyagent avec lui quand il est reutilise.
- **Les outputs et les noms de variables sont des contrats** : ils doivent suivre la specification au caractere pres.
- **`validation`, `postcondition` et `check` n'ont pas le meme role** : les deux premiers bloquent, le troisieme avertit.
- **Un fichier genere est un brouillon** : `-generate-config-out` impose toujours une relecture.

---

## Evolutions prevues

- Pipeline **GitHub Actions** : `fmt`, `validate`, `plan` sur chaque Pull Request, authentification AWS par **OIDC** (sans cle stockee).
- Scan de securite statique de l'IaC (Checkov ou tfsec) dans le pipeline.
- Separation des environnements (`dev`, `prod`) avec des states distincts.
- Projet suivant : infrastructure multi-tier AWS (VPC, ALB, Auto Scaling, RDS) entierement en Terraform.

---

## Auteur

**Mouhamadou Moustapha THIAM**
Ingenieur DevOps / DevSecOps

- GitHub : [mouhamoustaphathiam-cmd](https://github.com/mouhamoustaphathiam-cmd)
- Certification en preparation : HashiCorp Certified: Terraform Associate (004)