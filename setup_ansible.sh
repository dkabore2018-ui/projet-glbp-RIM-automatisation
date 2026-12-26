#!/bin/bash
# Reinstalle l'environnement Ansible apres un redemarrage de la machine de controle
apt update
apt install -y python3 python3-venv python3-pip git sshpass

if ! ~/venv-ansible/bin/ansible --version >/dev/null 2>&1; then
    rm -rf ~/venv-ansible
    python3 -m venv ~/venv-ansible
    ~/venv-ansible/bin/pip install ansible "paramiko==3.4.1"
fi

echo "Termine. Faire : source ~/venv-ansible/bin/activate"
