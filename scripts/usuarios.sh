Microsoft Windows [Versión 10.0.26200.9974]
(c) Microsoft Corporation. Todos los derechos reservados.

C:\Users\navi2>ssh natalia@127.0.0.1 -p 2222
natalia@127.0.0.1's password:
Welcome to Ubuntu 26.04.1 LTS (GNU/Linux 7.0.0-43-generic x86_64)

 * Documentation:  https://docs.ubuntu.com
 * Management:     https://landscape.canonical.com
 * Support:        https://ubuntu.com/pro

 System information as of Wed Nov 25 11:44:35 PM UTC 2026

  System load:             0.33
  Usage of /:              7.5% of 48.98GB
  Memory usage:            14%
  Swap usage:              0%
  Processes:               111
  Users logged in:         0
  IPv4 address for enp0s3: 10.0.2.15
  IPv6 address for enp0s3: fd17:625c:f037:2:a00:27ff:feca:8eb7

 * Canonical Workshop gives developers fast, composable, reproducible, and
   secure developer environments that are perfect for agentic workflows.

   https://ubuntu.com/workshop

Expanded Security Maintenance for Applications is not enabled.

84 updates can be applied immediately.
33 of these updates are standard security updates.
To see these additional updates run: apt list --upgradable

Enable ESM Apps to receive additional future security updates.
See https://ubuntu.com/esm or run: sudo pro status


Last login: Wed Nov 25 23:44:49 2026 from 10.0.2.2
natalia@srv-munoz:~$ mkdir -p ~/so-munoz/{config,scripts,docs}
natalia@srv-munoz:~$ cd ~/so-munoz
natalia@srv-munoz:~/so-munoz$ git remote add origin https://github.com/nataOsorio/so-munoz.git
fatal: not a git repository (or any of the parent directories): .git
natalia@srv-munoz:~/so-munoz$ git init
hint: Using 'master' as the name for the initial branch. This default branch name
hint: will change to "main" in Git 3.0. To configure the initial branch name
hint: to use in all of your new repositories, which will suppress this warning,
hint: call:
hint:
hint:   git config --global init.defaultBranch <name>
hint:
hint: Names commonly chosen instead of 'master' are 'main', 'trunk' and
hint: 'development'. The just-created branch can be renamed via this command:
hint:
hint:   git branch -m <name>
hint:
hint: Disable this message with "git config set advice.defaultBranchName false"
Initialized empty Git repository in /home/natalia/so-munoz/.git/
natalia@srv-munoz:~/so-munoz$ git remote add origin https://github.com/nataOsorio/so-munoz.git
natalia@srv-munoz:~/so-munoz$ echo "# so-munoz - Mi servidor en producción" > README.md
natalia@srv-munoz:~/so-munoz$ git commit -m "docs: crear README inicial"
On branch master

Initial commit

Untracked files:
  (use "git add <file>..." to include in what will be committed)
        README.md

nothing added to commit but untracked files present (use "git add" to track)
natalia@srv-munoz:~/so-munoz$ git add README.md
natalia@srv-munoz:~/so-munoz$ git commit -m "docs: crear README inicial"
[master (root-commit) 05ca8e5] docs: crear README inicial
 1 file changed, 1 insertion(+)
 create mode 100644 README.md
natalia@srv-munoz:~/so-munoz$ git branch -M main
natalia@srv-munoz:~/so-munoz$ git push -u origin main
Username for 'https://github.com': nataOsorio
Password for 'https://nataOsorio@github.com':
remote: Invalid username or token. Password authentication is not supported for Git operations.
fatal: Authentication failed for 'https://github.com/nataOsorio/so-munoz.git/'
natalia@srv-munoz:~/so-munoz$ git push -u origin main
Username for 'https://github.com': nataOsorio
Password for 'https://nataOsorio@github.com':
remote: Invalid username or token. Password authentication is not supported for Git operations.
fatal: Authentication failed for 'https://github.com/nataOsorio/so-munoz.git/'
natalia@srv-munoz:~/so-munoz$ git push -u origin main
Username for 'https://github.com': nataOsorio
Password for 'https://nataOsorio@github.com':
Enumerating objects: 3, done.
Counting objects: 100% (3/3), done.
Writing objects: 100% (3/3), 274 bytes | 274.00 KiB/s, done.
Total 3 (delta 0), reused 0 (delta 0), pack-reused 0 (from 0)
To https://github.com/nataOsorio/so-munoz.git
 * [new branch]      main -> main
branch 'main' set up to track 'origin/main'.
natalia@srv-munoz:~/so-munoz$ sudo groupadd desarrollo
[sudo: authenticate] Password:
natalia@srv-munoz:~/so-munoz$ sudo groupadd auditoria
groupadd: group 'auditoria' already exists
natalia@srv-munoz:~/so-munoz$ sudo useradd -m -s /bin/bash -G desarrollo nat_dev
natalia@srv-munoz:~/so-munoz$ sudo passwd nat_dev
New password:
Retype new password:
passwd: password updated successfully
natalia@srv-munoz:~/so-munoz$ sudo useradd -m -s /bin/bash -G auditoria auditor
natalia@srv-munoz:~/so-munoz$ sudo passwd auditor
New password:
Retype new password:
passwd: password updated successfully
natalia@srv-munoz:~/so-munoz$ sudo mkdir -p /srv/proyecto/codigo
natalia@srv-munoz:~/so-munoz$ sudo chown root:desarrollo /srv/proyecto/codigo
natalia@srv-munoz:~/so-munoz$ sudo chmod 2770 /srv/proyecto/codigo
natalia@srv-munoz:~/so-munoz$ sudo setfacl -m g:auditoria:rx /srv/proyecto/codigo
natalia@srv-munoz:~/so-munoz$ sudo setfacl -d -m g:auditoria:rx /srv/proyecto/codigo
natalia@srv-munoz:~/so-munoz$ echo "nat_dev ALL=(ALL) /bin/systemctl restart ssh" | sudo tee /etc/sudoers.d/nat_dev
sudo chmod 440 /etc/sudoers.d/nat_dev
nat_dev ALL=(ALL) /bin/systemctl restart ssh
natalia@srv-munoz:~/so-munoz$ echo "nat_dev ALL=(ALL) /bin/systemctl restart ssh" | sudo tee /etc/sudoers.d/nat_dev
nat_dev ALL=(ALL) /bin/systemctl restart ssh
natalia@srv-munoz:~/so-munoz$ sudo chmod 440 /etc/sudoers.d/nat_dev
natalia@srv-munoz:~/so-munoz$ sudo -l -U nat_dev
User nat_dev may run the following commands on srv-munoz:
    (ALL) /usr/bin/systemctl restart ssh
7natalia@srv-munoz:~/so-munoz$ ls -l /srv/proyecto
total 4
drwxrws---+ 2 root desarrollo 4096 Nov 29 22:15 codigo
natalia@srv-munoz:~/so-munoz$ sudo getfacl /srv/proyecto/codigo
getfacl: Removing leading '/' from absolute path names
# file: srv/proyecto/codigo
# owner: root
# group: desarrollo
# flags: -s-
user::rwx
group::rwx
group:auditoria:r-x
mask::rwx
other::---
default:user::rwx
default:group::rwx
default:group:auditoria:r-x
default:mask::rwx
default:other::---
7
natalia@srv-munoz:~/so-munoz$ git add . && git commit -m "feat: usuarios nat_dev, auditor, SGID y ACLs" && git push
On branch main
Your branch is up to date with 'origin/main'.

nothing to commit, working tree clean
natalia@srv-munoz:~/so-munoz$ mkdir -p scripts
natalia@srv-munoz:~/so-munoz$ nano scripts/usuarios.sh
