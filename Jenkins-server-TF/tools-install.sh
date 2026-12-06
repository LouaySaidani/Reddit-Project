#!/bin/bash
# Ubuntu 24.04 - exécuté automatiquement au premier démarrage (user_data, en root)
set -x
export DEBIAN_FRONTEND=noninteractive
export NEEDRESTART_MODE=a

# Swap de 6 Go (t3.medium = 4 Go de RAM seulement)
fallocate -l 6G /swapfile && chmod 600 /swapfile && mkswap /swapfile && swapon /swapfile
echo '/swapfile none swap sw 0 0' >> /etc/fstab

apt-get update -y
apt-get install -y fontconfig openjdk-21-jre openjdk-21-jdk curl wget unzip gnupg lsb-release apt-transport-https jq git

# Jenkins LTS (clé de signature 2026)
curl -fsSL https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key -o /usr/share/keyrings/jenkins-keyring.asc
echo "deb [signed-by=/usr/share/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/" > /etc/apt/sources.list.d/jenkins.list
apt-get update -y
apt-get install -y jenkins
systemctl enable --now jenkins

# Docker
apt-get install -y docker.io
usermod -aG docker jenkins
usermod -aG docker ubuntu
systemctl enable --now docker
chmod 666 /var/run/docker.sock

# SonarQube Community (Elasticsearch embarqué -> paramètres noyau)
sysctl -w vm.max_map_count=524288
sysctl -w fs.file-max=131072
echo "vm.max_map_count=524288" >> /etc/sysctl.conf
echo "fs.file-max=131072" >> /etc/sysctl.conf
# Mémoire limitée (~1,5 Go au total) pour tenir sur une t3.medium
docker run -d --name sonar --restart unless-stopped -p 9000:9000 \
  -e SONAR_SEARCH_JAVAOPTS="-Xms512m -Xmx512m" \
  -e SONAR_WEB_JAVAOPTS="-Xmx512m" \
  -e SONAR_CE_JAVAOPTS="-Xmx512m" \
  sonarqube:community

# AWS CLI v2
cd /tmp
curl -s "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o awscliv2.zip
unzip -q awscliv2.zip
./aws/install

# kubectl 1.35 (même version que le cluster EKS)
KVER=$(curl -Ls https://dl.k8s.io/release/stable-1.35.txt)
curl -LO "https://dl.k8s.io/release/$KVER/bin/linux/amd64/kubectl"
install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl

# Helm
curl -fsSL https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash

# Terraform
wget -qO- https://apt.releases.hashicorp.com/gpg | gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" > /etc/apt/sources.list.d/hashicorp.list
apt-get update -y
apt-get install -y terraform

# Trivy - version épinglée sûre (0.69.4 à 0.69.6 étaient piégées en mars 2026)
curl -sfL https://raw.githubusercontent.com/aquasecurity/trivy/main/contrib/install.sh | sh -s -- -b /usr/local/bin v0.69.3

systemctl restart jenkins
echo "INSTALLATION TERMINEE" > /tmp/install-done.txt
