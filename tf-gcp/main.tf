terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "6.8.0"
    }
    local = {
      source = "hashicorp/local"
      version = "2.7.0"
    }
  }
}

provider "google" {
  project = "terraform-490323"
  region  = "us-central1"
  zone    = "us-central1-a"
}

resource "google_compute_network" "vpc_network" {
  name = "terraform-vpc-network"
}

resource "google_compute_instance" "vm_instance" {
  name         = "terraform-test-instance"
  machine_type = "f1-micro"

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-11"
    }
  }

  network_interface {
    network = google_compute_network.vpc_network.name
    access_config {

    }
  }
}

resource "google_storage_bucket" "tf_education" {
  name          = "tf-education"
  location      = "US"
  # Should be false, but I'm setting to true so I can clean up my test stuff easily
  force_destroy = true

  public_access_prevention = "enforced"
  uniform_bucket_level_access = true
}

resource "local_file" "default" {
  file_permission = "0644"
  filename        = "${path.module}/backend.tf"

  # You can store the template in a file and use the templatefile function for
  # more modularity, if you prefer, instead of storing the template inline as
  # we do here.
  content = <<-EOT
  terraform {
    backend "gcs" {
      bucket = "${google_storage_bucket.tf_education.name}"
    }
  }
  EOT
}
