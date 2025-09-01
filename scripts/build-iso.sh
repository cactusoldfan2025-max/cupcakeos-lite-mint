#!/bin/bash
set -e

# CupcakeOS Lite Mint ISO Builder
# Based on Linux Mint Cinnamon

WORKDIR=$PWD/cupcakeos-mint-build
mkdir -p $WORKDIR/{chroot,iso}

echo "📦 Bootstrapping Linux Mint base..."
sudo debootstrap --arch=amd64 jammy $WORKDIR/chroot http://archive.ubuntu.com/ubuntu/

echo "🍰 Installing Cinnamon, Midori, and fonts..."
sudo chroot $WORKDIR/chroot /bin/bash <<EOF
apt update
apt install -y cinnamon-core midori fonts-noto-color-emoji lightdm xorg network-manager
apt clean
exit
EOF

echo "🗂️ Creating filesystem.squashfs..."
sudo mksquashfs $WORKDIR/chroot $WORKDIR/iso/filesystem.squashfs -e boot

echo "🔧 Copying kernel and initrd..."
sudo cp $WORKDIR/chroot/boot/vmlinuz-* $WORKDIR/iso/vmlinuz
sudo cp $WORKDIR/chroot/boot/initrd.img-* $WORKDIR/iso/initrd

echo "🎛️ Creating GRUB bootloader..."
mkdir -p $WORKDIR/iso/boot/grub
cat <<EOF | sudo tee $WORKDIR/iso/boot/grub/grub.cfg
set default=0
set timeout=5

menuentry "CupcakeOS Lite Mint" {
    linux /vmlinuz boot=live quiet splash
    initrd /initrd
}
EOF

echo "💿 Building ISO..."
ISO_NAME="cupcakeos-lite-mint.iso"
grub-mkrescue -o $ISO_NAME $WORKDIR/iso

echo "✅ Done! ISO ready: $ISO_NAME"
