## Summary information for systemd-nspawn containers (Fedora)

### Install ```systemd-container``` package

```
sudo dnf install -y systemd-container
```

### Creating a root system for nspawn container in fedora
```
sudo dnf -y --releasever=42 --installroot=/var/lib/machines/fedora-server-42 \
    --use-host-config --setopt=install_weak_deps=0 \
    --repo=fedora --repo=updates install passwd dnf fedora-release nano util-linux systemd systemd-networkd


sudo machinectl start fedora-server-42

sudo machinectl list


sudo systemd-nspawn --volatile \
          --set-credential=firstboot.locale:de_DE.UTF-8 \
          --set-credential=passwd.hashed-password.root:'$6$1WUFe8QLbPYgA44.$r2PZZCHKP5TP6dSwqiaT.gZIJM4nhzVNgUtfmUcLSmBMspyg1dvFmJzLIvOwEwKVQqDp33Z42qYhxJ0XUUNST/' -b -D ${PWD}/fedora-root

```

### Booting the root system
```
sudo systemd-nspawn -bD ${HOME}/fedora-root
```

```
mkdir -p ~/.cache/coder
curl -#fL -o ~/.cache/coder/coder_2.26.1_linux_amd64.rpm -C -  https://github.com/coder/coder/releases/download/v2.26.1/coder_2.26.1_linux_amd64.rpm
rpm -U .cache/coder/coder_2.26.1_linux_amd64.rpm  
usermod add alexjch
coder server
```

TODO:
1- map port host to container.
2- bind persistend data volume to save work.
3- add user or make ot the init


### References
* [Fedora Documentation - Setting up Systemd Nspawn Container](https://docs.fedoraproject.org/en-US/fedora-server/containerization/systemd-nspawn-setup/)
