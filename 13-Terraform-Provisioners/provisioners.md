# Terraform Provisioners on GCP

Provisioners are an escape hatch for tasks that happen during resource creation or destruction. They can be useful for bootstrapping, but they should be treated as a last resort because they are harder to test, re-run, and maintain than declarative Terraform resources.

## Provisioners Covered
- `local-exec`
- `remote-exec`
- `file`

## When to Use Provisioners
Use provisioners only when you cannot reasonably model the requirement with native Terraform resources or image/startup automation.

Typical cases:
- Run a local script after a resource is created
- Copy a file to a VM for a one-time bootstrap step
- Execute a short remote command to finalize setup
- Trigger integration with a system outside Terraform's provider ecosystem

## When NOT to Use Provisioners
Prefer these options first:
- `metadata_startup_script` for Google Compute Engine VMs
- cloud-init or instance templates for repeatable bootstrapping
- pre-baked images with Packer
- configuration management tools such as Ansible when lifecycle needs extend beyond creation time
- native Terraform resources or modules whenever a provider supports the action directly

Why avoid provisioners when possible:
- They are imperative, not declarative
- They can fail after the resource is already created
- They are harder to make idempotent
- They depend on connectivity, SSH keys, and timing
- Re-runs may behave differently from first runs

## GCP Examples

### 1. `local-exec`
Use `local-exec` to run a command on the machine executing Terraform.

```hcl
resource "google_compute_address" "vm_ip" {
  name   = "demo-static-ip"
  region = var.region
}

resource "null_resource" "notify_ip" {
  triggers = {
    public_ip = google_compute_address.vm_ip.address
  }

  provisioner "local-exec" {
    command = "echo Reserved IP: ${self.triggers.public_ip}"
  }
}
```

### 2. `file`
Use the `file` provisioner to copy a local file to a Compute Engine VM.

```hcl
resource "google_compute_instance" "bootstrap_vm" {
  name         = "bootstrap-vm"
  machine_type = "e2-medium"
  zone         = var.zone

  boot_disk {
    initialize_params {
      image = "projects/ubuntu-os-cloud/global/images/family/ubuntu-2204-lts"
    }
  }

  network_interface {
    subnetwork = google_compute_subnetwork.app.self_link
    access_config {}
  }

  metadata = {
    ssh-keys = "${var.vm_user}:${file("${path.module}/id_rsa.pub")}"
  }

  connection {
    type        = "ssh"
    host        = self.network_interface[0].access_config[0].nat_ip
    user        = var.vm_user
    private_key = file("${path.module}/id_rsa")
  }

  provisioner "file" {
    source      = "scripts/bootstrap.sh"
    destination = "/home/${var.vm_user}/bootstrap.sh"
  }
}
```

### 3. `remote-exec`
Use `remote-exec` to run commands on the VM after Terraform can connect to it.

```hcl
resource "google_compute_instance" "bootstrap_vm" {
  name         = "bootstrap-vm"
  machine_type = "e2-medium"
  zone         = var.zone

  boot_disk {
    initialize_params {
      image = "projects/ubuntu-os-cloud/global/images/family/ubuntu-2204-lts"
    }
  }

  network_interface {
    subnetwork = google_compute_subnetwork.app.self_link
    access_config {}
  }

  metadata = {
    ssh-keys = "${var.vm_user}:${file("${path.module}/id_rsa.pub")}"
  }

  connection {
    type        = "ssh"
    host        = self.network_interface[0].access_config[0].nat_ip
    user        = var.vm_user
    private_key = file("${path.module}/id_rsa")
  }

  provisioner "remote-exec" {
    inline = [
      "chmod +x /home/${var.vm_user}/bootstrap.sh",
      "sudo /home/${var.vm_user}/bootstrap.sh"
    ]
  }
}
```

## Preferred GCP Alternative: Startup Script
For Compute Engine, startup scripts are usually cleaner than provisioners because the VM config stays self-contained.

```hcl
resource "google_compute_instance" "web" {
  name         = "web"
  machine_type = "e2-medium"
  zone         = var.zone

  boot_disk {
    initialize_params {
      image = "projects/ubuntu-os-cloud/global/images/family/ubuntu-2204-lts"
    }
  }

  network_interface {
    subnetwork = google_compute_subnetwork.app.self_link
    access_config {}
  }

  metadata_startup_script = <<-EOT
    #!/bin/bash
    apt-get update
    apt-get install -y nginx
    systemctl enable nginx
    systemctl start nginx
  EOT
}
```

## Best Practices
- Prefer provider resources, startup scripts, or cloud-init before provisioners
- Keep provisioner commands short, deterministic, and idempotent
- Use `triggers` carefully when a `null_resource` is involved
- Avoid storing private keys in version control
- Limit SSH exposure with firewall rules and temporary access where possible
- Separate infrastructure provisioning from long-running app configuration
- Document why a provisioner is necessary whenever you add one
- Test failure paths, not just successful creation paths

## Summary
Provisioners can help in edge cases, especially in GCP VM bootstrapping labs, but they should not be your default pattern. Reach for startup scripts, images, and native provider resources first.
