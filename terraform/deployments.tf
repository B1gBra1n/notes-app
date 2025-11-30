resource "kubernetes_deployment" "notes_db" {
  metadata {
    name      = "notes-db"
    namespace = "notesapp"
    labels = {
      app = "notes-db"
    }
  }

  spec {
    replicas = 1

    selector {
      match_labels = {
        app = "notes-db"
      }
    }

    template {
      metadata {
        labels = {
          app = "notes-db"
        }
      }

      spec {
        container {
          name  = "db"
          image = "postgres:15"
          port {
            container_port = 5432
          }

          env {
            name  = "POSTGRES_DB"
            value = "notes"
          }

          env {
            name  = "POSTGRES_USER"
            value = "notes"
          }

          env {
            name  = "POSTGRES_PASSWORD"
            value = "notes"
          }

          volume_mount {
            name       = "notes-db-storage"
            mount_path = "/var/lib/postgresql/data"
          }
        }

        volume {
          name = "notes-db-storage"

          persistent_volume_claim {
            claim_name = "notes-db-pvc"
          }
        }
      }
    }
  }
}

resource "kubernetes_deployment" "notes_api" {
  metadata {
    name      = "notes-api"
    namespace = "notesapp"
    labels = {
      app = "notes-api"
    }
  }

  spec {
    replicas = 1

    selector {
      match_labels = {
        app = "notes-api"
      }
    }

    template {
      metadata {
        labels = {
          app = "notes-api"
        }
      }

      spec {
        container {
          name  = "api"
          image = "notes-api:latest"
          image_pull_policy = "Never"
          port {
            container_port = 5000
          }

          env {
            name  = "DB_HOST"
            value = "notes-db"
          }

          env {
            name  = "DB_NAME"
            value = "notes"
          }

          env {
            name  = "DB_USER"
            value = "notes"
          }

          env {
            name  = "DB_PASSWORD"
            value = "notes"
          }
        }
      }
    }
  }
}

resource "kubernetes_deployment" "notes_frontend" {
  metadata {
    name      = "notes-frontend"
    namespace = "notesapp"
    labels = {
      app = "notes-frontend"
    }
  }

  spec {
    replicas = 1

    selector {
      match_labels = {
        app = "notes-frontend"
      }
    }

    template {
      metadata {
        labels = {
          app = "notes-frontend"
        }
      }

      spec {
        container {
          name  = "frontend"
          image = "notes-frontend:latest"
          image_pull_policy = "Never"
          port {
            container_port = 80
          }
        }
      }
    }
  }
}