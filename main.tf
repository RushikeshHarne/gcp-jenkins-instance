# Configure the Google Cloud provider
terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

provider "google" {
  # Replace with your actual project ID and region
  project = "project-1-470815"
  region  = "us-central1"
  zone    = "us-central1-a"
}

# --- VPC Network ---
resource "google_compute_network" "vpc_network" {
  name                    = "vpc-network-for-tf"
  auto_create_subnetworks = true
}

# --- Firewall Rule to allow SSH and HTTP ---
resource "google_compute_firewall" "allow_web_ssh" {
  name    = "firewall-allow-web-ssh"
  network = google_compute_network.vpc_network.name

  allow {
    protocol = "tcp"
    ports    = ["22", "80"] # Allow SSH (22) and HTTP (80)
  }

  source_ranges = ["0.0.0.0/0"]
}

# --- GCP Compute Instance ---
resource "google_compute_instance" "vm_instance" {
  name         = "terraform-ci-cd-vm"
  machine_type = "e2-micro"
  
  # Boot disk configuration
  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-11"
    }
  }

  # Network interface configuration
  network_interface {
    subnetwork = google_compute_network.vpc_network.name
    
    # Access Config to assign a public IP address
    access_config {
      # Empty block to assign a public IP
    }
  }

  # Apply the firewall rule by implicitly being in the network
  # The instance is launched into the network created above.
  tags = ["http-server", "ssh-server"]
}

# --- Output the Instance's Public IP Address ---
output "instance_ip_address" {
  value = google_compute_instance.vm_instance.network_interface[0].access_config[0].nat_ip
}
