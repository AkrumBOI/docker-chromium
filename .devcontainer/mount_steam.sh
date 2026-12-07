#!/bin/bash
command -v rclone >/dev/null 2>&1 && command -v fusermount3 >/dev/null 2>&1 || (sudo apt-get update && sudo apt-get install -y rclone fuse3)
grep -q "^user_allow_other" /etc/fuse.conf || echo "user_allow_other" | sudo tee -a /etc/fuse.conf >/dev/null
grep -q "ain.net" /etc/hosts || echo "205.134.187.67 ain.net authenticate.ain.net" | sudo tee -a /etc/hosts >/dev/null
if [ ! -f ~/.config/rclone/rclone.conf ]; then
  python3 -c 'import os; p = os.environ.get("TheAkrum_BOI1", ""); accounts = ["29abdallah.akrum@scsmustangs.org", "specialeducationacorn@gmail.com", "spedfortnitekid@gmail.com", "notspecialeducation@gmail.com", "theycallmekrum@gmail.com"]; names = ["cloud", "cloud2", "cloud3", "cloud4", "cloud5"]; cfg = "".join(f"[{n}]\ntype = swift\nuser = {a}\nkey = {p}\nauth = http://ain.net = storage\nauth_version = 2\n\n" for n, a in zip(names, accounts)); up = " ".join(f"{n}:{a}/SteamLibrary" for n, a in zip(names, accounts)); cfg += f"[union_steam]\ntype = union\nupstreams = {up}\ncreate_policy = mfs\naction_policy = epall\nsearch_policy = ff\n"; os.makedirs(os.path.expanduser("~/.config/rclone"), exist_ok=True); open(os.path.expanduser("~/.config/rclone/rclone.conf"), "w").write(cfg)'
fi
mkdir -p ~/CloudSteam
fusermount -uz ~/CloudSteam 2>/dev/null
rclone mount union_steam: ~/CloudSteam --allow-other --uid $(id -u) --gid $(id -g) --umask 000 --transfers 8 --bwlimit 10000k --vfs-cache-mode full --vfs-cache-max-size 1G --vfs-write-back 5s --vfs-disk-space-total-size 200G --daemon
sleep 1
sudo mount --make-rshared ~/CloudSteam
