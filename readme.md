Ansible files for managing classroom machines at GJK.

There are two classrooms, POV and POM. All machines are running [Void Linux](https://voidlinux.org/) with [Gnome](https://www.gnome.org/) in dual-boot with Windows.

GDM configuration can be found at <https://help.gnome.org/system-admin-guide/index.html>.

## New client installation

There are several differences in the hardware. System installation is usually done in EFI, ~though MBR still exists on older machines in POV~.

- Install Void
- Update `xbps`: `xbps-install -Su xbps`
- Install `python3` and `avahi`: `xbps-install python3 avahi`
- Enable `avahi` service: `ln -s /etc/sv/avahi-daemon/ /var/service/`
- Enable `sshd` service: `ln -s /etc/sv/sshd/ /var/service`
- Import your SSH key to `/root/.ssh/authorized_keys`

Void has `prohibit-password` for root in the default `sshd` configuration. Post-installation setup can be automated using a script or USB keyboard injector.

## Project layout

```
setup.yaml                 # wrapper for playbooks/site.yaml
playbooks/                 # site.yaml, reboot.yaml, shutdown.yaml
inventories/gjk/           # hosts.ini and group_vars
roles/                     # one role per feature
requirements.yml           # required collections
```

Install the required collections with `ansible-galaxy collection install -r requirements.yml`.

### Roles

| Role       | Hosts      | Description                                              |
|------------|------------|----------------------------------------------------------|
| `ssh`      | all        | Authorized SSH keys (`ssh_keys` in group vars)           |
| `base`     | all        | Avahi, chrony, disabled services                         |
| `users`    | all        | Root shell, user `student`                               |
| `packages` | all        | Repositories, upgrade, package lists, cache cleanup      |
| `graphics` | all        | GPU drivers, see `graphics_vendors`                      |
| `flatpak`  | all        | Flatpak, Flathub and applications                        |
| `gnome`    | all        | Gnome, GDM autologin and dconf settings                  |
| `pipewire` | all        | Sound                                                    |
| `grub`     | all        | GRUB configuration                                       |
| `firefox`  | all        | Firefox extensions                                       |
| `bakalari` | `bakalari` | Bakaláři shortcut, the group contains teachers           |
| `trezor`   | `trezor`   | Trezor Suite and udev rules                              |
| `libvirt`  | `libvirt`  | Libvirt and virt-manager                                 |
| `docker`   | `docker`   | Docker, set `docker_enabled: false` to remove it again   |

The optional roles (`bakalari`, `trezor`, `libvirt`, `docker`) only run on hosts in the inventory group of the same name. Groups `trezor`, `libvirt` and `docker` are empty, add hosts to `inventories/gjk/hosts.ini` to enable them.

## Running a playbook

Here are some examples for running a playbook.

```
ansible-playbook setup.yaml
ansible-playbook -l teachers setup.yaml
ansible-playbook -l VU00.local setup.yaml
ansible-playbook --key-file ~/.ssh/keys/gjk-ansible setup.yaml
ansible-playbook playbooks/reboot.yaml
ansible-playbook playbooks/shutdown.yaml
```

Every role has a tag with its name, `software` covers `packages` and `graphics`.

```
ansible-playbook -t grub setup.yaml
ansible-playbook -t grub,software setup.yaml
ansible-playbook --skip-tags software setup.yaml
```

The system upgrade and the cleanup (xbps cache, old kernels) have their own tags, or can be disabled with variables.

```
ansible-playbook --skip-tags upgrade,cleanup setup.yaml
ansible-playbook -e packages_upgrade=false setup.yaml
ansible-playbook -t upgrade setup.yaml
```

## SSH configuration

You should setup your ssh to avoid unnecessary settings when running a playbook, for example:

```
Host VU* MU*
	User root
	IdentityFile ~/.ssh/keys/gjk-ansible
	StrictHostKeyChecking no
	UserKnownHostsFile=/dev/null
```
