#! /bin/bash

# Install KVM Packages
echo "Installing KVM Packages...";
sudo apt update;
sudo apt install -y qemu-system-x86 libvirt-daemon-system \
libvirt-clients bridge-utils virtinst virt-manager cpu-checker;

# Verify the Installation
echo "Verifying Installation...";
sudo kvm-ok;

echo "Verifying KVM kernel modules are loaded...";
lsmod | grep kvm;

echo "Status of libvirt daemon:";
sudo systemctl status libvirtd;

echo "Installed QEMU version is:";
qemu-system-x86_64 --version;

echo "Installed virsh version is:";
virsh version;

echo "Validating host...";
sudo virt-host-validate;

# Add Your User to libvirt and kvm Groups
echo "Adding user to libvirt and kvm groups";
sudo usermod -aG libvirt,kvm $USER;
su $USER;
exit;
