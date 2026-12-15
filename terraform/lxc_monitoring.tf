resource "proxmox_virtual_environment_container" "monitoring" {
  unprivileged = true
  description  = "Managed by Terraform."
  node_name    = var.proxmox_node
  vm_id        = 120

  initialization {
    hostname = var.monitoring_server

    ip_config {
      ipv4 {
        address = "dhcp"
      }
    }

    user_account {
      keys = [var.ssh_public_key]
    }
  }

  cpu {
    cores = 2
  }

  memory {
    # 1 GB ficava no limite com um dashboard aberto; folga para Alertmanager, Alloy e blackbox (Fase 2).
    # Numa LXC é teto, não reserva: o host só entrega o que os processos usam.
    dedicated = 4096
  }

  disk {
    datastore_id = var.storage_pool
    size         = 20
  }

  network_interface {
    name   = "eth0"
    bridge = var.network_bridge
    # MAC fixo: o IP 10.10.10.13 vem da reserva DHCP no OPNsense (homelab-network, setup_opnsense.yml)
    mac_address = "BC:24:11:D1:3C:97"
  }

  operating_system {
    template_file_id = var.lxc_template
    type             = "debian"
  }

  features {
    nesting = true
    keyctl  = true # requer root@pam no Proxmox; update in-place via API falha com 403 - aplicar manualmente com: pct set 120 -features nesting=1,keyctl=1
    # tun requer configuração manual: echo "lxc.cgroup2.devices.allow: c 10:200 rwm" >> /etc/pve/lxc/120.conf && echo "lxc.mount.entry: /dev/net/tun dev/net/tun none bind,create=file" >> /etc/pve/lxc/120.conf
  }
}