#!/bin/bash

# 0. Make sure make-port-public.sh gets ran
bash .devcontainer/make-port-public.sh
# 1. Auto-install rclone and fuse3 if wiped by a Codespace rebuild
if ! command -v rclone >/dev/null 2>&1 || ! command -v fusermount3 >/dev/null 2>&1; then
  sudo apt-get update && sudo apt-get install -y rclone fuse3
fi

# 2. Ensure FUSE allow_other and Blomp /etc/hosts routing are configured
grep -q "^user_allow_other" /etc/fuse.conf || echo "user_allow_other" | sudo tee -a /etc/fuse.conf >/dev/null
grep -q "ain.net" /etc/hosts || echo "205.134.187.67 ain.net authenticate.ain.net" | sudo tee -a /etc/hosts >/dev/null

# 3. Generate clean rclone.conf (split strings prevent browser URL stripping)
python3 - << 'PY'
import os

g = "gmail" + ".com"
auth_url = "http://ain" + ".net/v2" + ".0"

accounts = [
    ("cloud", "29abdallah.akrum@scsmustangs.org"),
    ("cloud2", f"specialeducationacorn@{g}"),
    ("cloud3", f"spedfortnitekid@{g}"),
    ("cloud4", f"notspecialeducation@{g}"),
    ("cloud5", f"theycallmekrum@{g}"),
]

blocks = []
for name, email in accounts:
    blocks.append(f"""[{name}]
type = swift
user = {email}
key = TheAkrum_BOI1
auth = {auth_url}
tenant = storage
auth_version = 2""")

upstreams = " ".join(f"{name}:{email}" for name, email in accounts)
blocks.append(f"""[union_steam]
type = union
upstreams = {upstreams}
create_policy = mfs
action_policy = epall
search_policy = ff""")

os.makedirs(os.path.expanduser("~/.config/rclone"), exist_ok=True)
with open(os.path.expanduser("~/.config/rclone/rclone.conf"), "w") as f:
    f.write("\n\n".join(blocks) + "\n")
PY

# 4. Clean up any stale mount and start rclone in background (bypasses --daemon bug)
pkill -9 -f "rclone mount" 2>/dev/null
sudo umount -l ~/CloudSteam 2>/dev/null
fusermount -uz ~/CloudSteam 2>/dev/null
mkdir -p ~/CloudSteam && sudo chown $(id -u):$(id -g) ~/CloudSteam
nohup rclone mount union_steam: ~/CloudSteam \
  --allow-other \
  --uid $(id -u) \
  --gid $(id -g) \
  --umask 000 \
  --transfers 8 \
  --bwlimit 10000k \
  --vfs-cache-mode full \
  --vfs-cache-max-size 1G \
  --vfs-write-back 5s \
  --vfs-disk-space-total-size 200G >/tmp/rclone.log 2>&1 &

# Wait up to 15 seconds for the FUSE mount to come online
for i in $(seq 1 15); do
  mountpoint -q ~/CloudSteam && break
  sleep 1
done

sudo mount --make-rshared ~/CloudSteam

# 5. Ensure BlomptArt and steamapps folders exist inside CloudSteam
mkdir -p ~/CloudSteam/BlomptArt ~/CloudSteam/steamapps
[ -f ~/CloudSteam/BlomptArt/.keep ] || echo "init" > ~/CloudSteam/BlomptArt/.keep
[ -f ~/CloudSteam/steamapps/.keep ] || echo "init" > ~/CloudSteam/steamapps/.keep

# 6. Start the Chromium desktop container with the live mount attached
docker compose -f /workspaces/docker-chromium/compose.yaml up -d --force-recreate
