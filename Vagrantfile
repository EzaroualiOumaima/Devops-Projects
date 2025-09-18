# Vagrantfile: Web (Ubuntu 22.04) + DB (CentOS Stream 9) avec SQL externe
Vagrant.configure("2") do |config|
  
  # ----------------------
  # WEB SERVER (Ubuntu)
  # ----------------------
  config.vm.define "web-server" do |web|
    web.vm.box      = "ubuntu/jammy64"
    web.vm.hostname = "web-server"

    # Réseau privé pour parler à la DB  
    web.vm.network "private_network", ip: "192.168.56.10"

    # Expose HTTP pour l’hôte (évite le bridged)
    web.vm.network "forwarded_port", guest: 80, host: 8080, auto_correct: true

    # Dossier synchronisé: ./website -> /var/www/html (tu peux y mettre ton propre site)
    config.vm.synced_folder "./minigame", "/var/www/html", create: true


    web.vm.provision "shell", path: "scripts/provision-web-ubuntu.sh"

    web.vm.provider "virtualbox" do |vb|
      vb.memory = 1024
      vb.cpus   = 1
    end
  end

  # ----------------------
  # DB SERVER (CentOS 9)
  # ----------------------
  config.vm.define "db-server" do |db|
    db.vm.box      = "generic/centos9s" # alternatif: "centos/stream9" si nécessaire
    db.vm.hostname = "db-server"

    # Réseau privé (avec le web)
    db.vm.network "private_network", ip: "192.168.56.20"

    # Expose MySQL sur l’hôte
    db.vm.network "forwarded_port", guest: 3306, host: 3307, auto_correct: true

    # Provision: script + variables (root pwd, db name, user, pwd)
    db.vm.provision "shell",
      path: "scripts/provision-db-centos.sh",
      args: ["RootPwd!2025", "demo_db", "appuser", "AppPwd!2025"]

    # Copier les fichiers SQL (Option 2)
    db.vm.provision "file", source: "database/create-table.sql",      destination: "/tmp/create-table.sql"
    db.vm.provision "file", source: "database/insert-demo-data.sql", destination: "/tmp/insert-demo-data.sql"

    db.vm.provider "virtualbox" do |vb|
      vb.memory = 1024
      vb.cpus   = 1
    end
  end
end
