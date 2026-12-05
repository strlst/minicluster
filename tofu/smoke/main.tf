terraform {
  required_providers {
    libvirt = {
      source  = "dmacvicar/libvirt"
      version = "~> 0.9.9"
    }
  }
}

provider "libvirt" {
  uri = "qemu:///system"
}

resource "libvirt_pool" "smoke" {
  name = "smoke"
  type = "dir"
  target = {
    path   = "/var/lib/libvirt/images/smoke"
  }
}

resource "libvirt_domain" "smoke" {
  name        = "smoke"
  type        = "kvm"
  memory      = 1024
  memory_unit = "MiB"
  vcpu        = 1
  cpu = {
    mode = "host-passthrough"
  }
  os = {
    type         = "hvm"
    type_arch    = "x86_64"
    type_machine = "q35"
    boot_devices = [{ dev = "hd" }]
  }
  devices = {
    interfaces = [
      {
        source = {
          network = {
            network = "default"
          }
        }
        model = {
          type = "virtio"
        }
      }
    ]
    consoles = [{
      target = { type = "serial", port = 0 }
    }]
  }
}

