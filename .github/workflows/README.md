# Azure OS

A Debian 13 based Linux system with the Xfce desktop, your logo, and a graphical installer.
This kit builds the ISO. You need internet, about 20 GB free and a 64-bit Intel/AMD PC.

## Build

On Debian 13 (a virtual machine is fine):

    sudo bash build.sh

Or with Docker, from inside this folder (Linux, or Windows PowerShell):

    docker run --rm --privileged --platform linux/amd64 -v "${PWD}:/src" debian:trixie bash -c "cp -r /src /opt/kit && bash /opt/kit/build.sh && cp /opt/kit/azure-os.iso /src/"

## Try it

Boot `azure-os.iso` in VirtualBox (Debian 64-bit, 4 GB RAM, 25 GB disk).
Live login, if asked: user `azure`, password `live`.
To install, open the installer from the desktop or menu.

Installing on a real PC can erase the disk. Test in a virtual machine first.
