# Persistent Volume Claim pour Postgres
resource "kubernetes_persistent_volume_claim" "notes_db_pvc" {
  metadata {
    name      = "notes-db-pvc"
    namespace = "notesapp"
  }

  spec {
    access_modes = ["ReadWriteOnce"]

    resources {
      requests = {
        storage = "1Gi"
      }
    }
  }
}
