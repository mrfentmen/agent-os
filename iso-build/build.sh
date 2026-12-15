# live-build config for AgentOS ISO (run inside Ubuntu 24.04 build VM)
# sudo apt install live-build -y && sudo ./iso-build/build.sh
lb config --distribution noble \
  --archive-areas "main restricted universe multiverse" \
  --binary-images iso-hybrid \
  --debian-installer live \
  --iso-application AgentOS --iso-volume AgentOS-0.1
echo "agentos packages:" && cat iso-build/packages.agentos
cp iso-build/packages.agentos config/package-lists/agentos.list.chroot
cp -r system/ config/includes.chroot/etc/agentos-src/
sudo lb build
