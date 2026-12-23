#!/usr/bin/env bash
set -euo pipefail
umask 077
cd "$HOME/.local/share/isp-lab"
cfg="$HOME/.config/isp-lab"
export ANSIBLE_COLLECTIONS_PATH="$PWD/collections"
export ANSIBLE_HOST_KEY_CHECKING=True
export ANSIBLE_PARAMIKO_HOST_KEY_AUTO_ADD=False
export ANSIBLE_NETWORK_CLI_SSH_TYPE=paramiko
exec "$PWD/venv/bin/ansible-playbook" -i inventory.ini "$@" --vault-password-file "$cfg/vault-pass" -e "@$cfg/vault.yml" -e 'ansible_password={{ router_passwords[inventory_hostname] }}'
