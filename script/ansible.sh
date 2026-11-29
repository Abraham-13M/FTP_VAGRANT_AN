#!/usr/bin/env bash

set -xeu

# Instalar Ansible
apt-get update
apt-get install -y ansible ansible-lint whois dnsutils curl

cd /home/vagrant

# Copiar las claves privadas
mkdir -p private_keys

cp -vf /vagrant/.vagrant/machines/dns/virtualbox/private_key private_keys/dns.key.rsa
cp -vf /vagrant/.vagrant/machines/negocio/virtualbox/private_key private_keys/negocio.key.rsa

chown -R vagrant:vagrant private_keys
chmod 700 private_keys
chmod 600 private_keys/*.rsa

# Copiar los archivos de Ansible
cp -vf /vagrant/ansible.cfg .
cp -vf /vagrant/inventory.yml .
cp -vf /vagrant/requirements.yml .
cp -vrf /vagrant/dns .

chown vagrant:vagrant ansible.cfg inventory.yml requirements.yml
chown -R vagrant:vagrant dns

 cp -vrf /vagrant/web .
 chown -R vagrant:vagrant web
 cp -vrf /vagrant/ftp .
 chown -R vagrant:vagrant ftp

# Instalar dependencias de Ansible
runuser -u vagrant -- ansible-galaxy collection install -r requirements.yml

# Copiar la contraseña de Vault
install -m 600 -o vagrant -g vagrant /vagrant/vault_pass.txt /home/vagrant/.vault_pass.txt

# Provisionar los servidores
runuser -u vagrant -- ansible-playbook dns/dns.yml
runuser -u vagrant -- ansible-playbook web/web.yml
runuser -u vagrant -- ansible-playbook ftp/ftp.yml --vault-password-file /home/vagrant/.vault_pass.txt