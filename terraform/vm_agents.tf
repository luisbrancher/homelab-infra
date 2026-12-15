resource "proxmox_virtual_environment_vm" "agents" {
  name      = var.agents_server
  node_name = var.proxmox_node
  vm_id     = 125
  # Proxmox keeps tags sorted: listed in that order so the plan stays clean.
  tags = ["agent", "terraform"]

  clone {
    vm_id = var.vm_template_id
  }

  cpu {
    cores = 4
    type  = "host"
  }

  # Ballooning: up to 8 GB, but Proxmox can reclaim down to 2 GB when the host runs short (above ~80% RAM).
  memory {
    dedicated = 8192
    floating  = 2048
  }

  agent {
    enabled = true
  }

  disk {
    interface    = "scsi0"
    size         = 32 # template 9000 is 31G; a clone cannot shrink
    datastore_id = var.storage_pool
    discard      = "on"
    ssd          = true
  }

  network_device {
    bridge = var.network_bridge
    model  = "virtio"
    # MAC fixo: o IP 10.10.10.25 vem da reserva DHCP no OPNsense (homelab-network, setup_opnsense.yml).
    mac_address = "BC:24:11:69:87:9C"
  }

  initialization {
    ip_config {
      ipv4 {
        address = "dhcp"
      }
    }
    user_account {
      keys = [var.ssh_public_key]
    }
  }
}
