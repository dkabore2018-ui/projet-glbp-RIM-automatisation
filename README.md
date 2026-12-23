# Automatisation de la haute disponibilité avec GLBP

Projet d'Architecture des réseaux, RIM 1, Institut Supérieur de Technologies (IST), année 2026-2027.
Groupe III : KABORE Kenzi, KALMOGHO Gloria, KIENDREBEOGO Francis.
Enseignant : NADEMBEGA Adama.

## Objectif

Déployer et vérifier automatiquement le protocole GLBP (Gateway Load Balancing Protocol) sur trois routeurs Cisco, avec Ansible, dans une topologie simulée sous GNS3.

Le GLBP fournit une seule adresse IP virtuelle de passerelle (`192.168.10.1`) tout en répartissant le trafic entre plusieurs routeurs. Chaque routeur est forwarder d'une adresse MAC virtuelle, et l'un d'eux joue le rôle d'AVG (Active Virtual Gateway).

## Architecture

| Équipement | Interface | Adresse | Rôle GLBP |
|---|---|---|---|
| R1 | FastEthernet0/0 | 192.168.10.2/24 | AVG, priorité 110 |
| R2 | FastEthernet0/0 | 192.168.10.3/24 | Standby, priorité 100 |
| R3 | FastEthernet0/0 | 192.168.10.4/24 | Listen, priorité 90 |
| IP virtuelle GLBP | - | 192.168.10.1 | Passerelle des clients |
| PC1, PC2 | e0 | 192.168.10.21 et .22 | Clients |
| ANSIBLE | eth0 | 192.168.10.10/24 | Machine de contrôle |

Tous les équipements du LAN sont reliés à un switch (SW-LAN). La machine de contrôle possède une seconde interface (eth1) reliée à un nœud NAT pour accéder à Internet.

## Outils

- **GNS3** et sa VM : simulation (routeurs Cisco c7200)
- **Ansible** (collection `cisco.ios`) : moteur d'automatisation, sans agent, via SSH
- **Jinja2** : modèle de configuration GLBP
- **YAML** : inventaire, variables et playbooks
- **Git / GitHub** : versionning

## Structure du dépôt

```
.
├── ansible.cfg                       # réglages d'Ansible
├── inventory/
│   ├── hosts.yml                     # liste des routeurs
│   ├── group_vars/glbp_routers.yml   # variables communes
│   └── host_vars/R1.yml, R2.yml, R3.yml   # priorité GLBP de chaque routeur
├── templates/
│   ├── glbp.j2                       # modèle de configuration GLBP
│   └── tracking.j2                   # modèle de tracking (non déployé)
├── playbooks/
│   ├── 01_base_config.yml            # configuration de base (optionnel)
│   ├── 02_deploy_glbp.yml            # déploiement du GLBP
│   └── 03_verify_glbp.yml            # vérification automatique
├── configs_backup/                   # sauvegardes des configurations
└── docs/captures/                    # captures d'écran du rapport
```

## Prérequis

- Une machine Linux de contrôle (ici un conteneur Ubuntu dans GNS3) avec Python 3
- Les routeurs joignables en SSH, avec un utilisateur de niveau 15
- Ansible et la collection Cisco :

```
python3 -m venv ~/venv-ansible
source ~/venv-ansible/bin/activate
pip install ansible "paramiko==3.4.1"
ansible-galaxy collection install cisco.ios ansible.netcommon
```

Les routeurs c7200 n'acceptent que d'anciens algorithmes SSH : une version récente de paramiko ne peut pas s'y connecter, d'où la version fixée ci-dessus.

## Utilisation

```
git clone https://github.com/dkabore2018-ui/projet-glbp-RIM-automatisation.git
cd projet-glbp-RIM-automatisation
source ~/venv-ansible/bin/activate

# Tester la connexion aux routeurs
ansible glbp_routers -m cisco.ios.ios_command -a "commands='show ip interface brief'"

# Déployer le GLBP
ansible-playbook playbooks/02_deploy_glbp.yml

# Vérifier le résultat
ansible-playbook playbooks/03_verify_glbp.yml
```

Relancer le déploiement ne modifie rien si les routeurs sont déjà conformes (`changed=0`) : le playbook est idempotent.

## Tests réalisés

- Déploiement : `changed=2` au premier lancement, `changed=0` au second
- Vérification automatique : les trois routeurs conformes, R1 confirmé AVG
- Partage de charge : PC1 et PC2 obtiennent des adresses MAC différentes pour la même passerelle
- Bascule : après l'arrêt de R1, R2 devient AVG et le trafic reprend

## Limites connues

- Le routeur n'affiche pas les valeurs par défaut (priorité 100, `round-robin`) : le modèle ne les écrit donc que si elles diffèrent, pour rester idempotent.
- Si une valeur revient à sa valeur par défaut, l'ancienne ligne n'est pas retirée automatiquement du routeur.
- Les identifiants de laboratoire sont en clair dans `group_vars`. En production, il faut utiliser Ansible Vault.
- La configuration de base des routeurs (adresses et SSH) est faite à la main, car Ansible ne peut pas joindre un routeur sans cet accès initial.

## Gestion des versions

Branche `main` pour la version stable, historique des commits dans le dépôt, version finale marquée par le tag `v1.0`.