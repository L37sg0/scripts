#! /bin/bash
# Check user groups and if able to use kvm no-root
set -u

export LIBVIRT_DEFAULT_URI="${LIBVIRT_DEFAULT_URI:-qemu:///system}";

echo "User and KVM check:";
groups;
virsh list --all || true;

# Load vhost_net for Better Network Performance
echo "Checking if vhost_net loaded...";
if lsmod | grep -q "^vhost_net\b"; then
  echo "vhost_net is loaded!";
  lsmod | grep "^vhost_net\b";
else
  echo "vhost_net is not loaded!";
  echo "Enabling vhost_net...";
  sudo modprobe vhost_net;

  echo "Ensuring vhost_net is in /etc/modules..."
  if ! grep -qx "vhost_net" /etc/modules 2>/dev/null; then
    echo "vhost_net" | sudo tee -a /etc/modules >/dev/null
  fi

  lsmod | grep "^vhost_net\b" || true;
fi

# Check if default network is active
if virsh net-info default >/dev/null 2>&1 && virsh net-info default | grep -qE "^Active:\s+yes"; then
  echo "Default network is active!"
  virsh net-list --all
else
  echo "Default network is not active! Starting..."
  virsh net-start default
  virsh net-autostart default
  virsh net-list --all
fi
