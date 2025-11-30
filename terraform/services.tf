# Service pour Postgres
resource "kubernetes_service" "notes_db" {
  metadata {
    name      = "notes-db"
    namespace = "notesapp"
    labels = {
      app = "notes-db"
    }
  }

  spec {
    selector = {
      app = "notes-db"
    }

    port {
      port        = 5432
      target_port = 5432
    }

    type = "ClusterIP"
  }
}

# Service pour l'API Flask
resource "kubernetes_service" "notes_api" {
  metadata {
    name      = "notes-api"
    namespace = "notesapp"
    labels = {
      app = "notes-api"
    }
  }

  spec {
    selector = {
      app = "notes-api"
    }

    port {
      port        = 5000
      target_port = 5000
    }

    type = "ClusterIP"
  }
}

# Service pour le frontend Nginx
resource "kubernetes_service" "notes_frontend" {
  metadata {
    name      = "notes-frontend"
    namespace = "notesapp"
    labels = {
      app = "notes-frontend"
    }
  }

  spec {
    selector = {
      app = "notes-frontend"
    }

    port {
      port        = 80
      target_port = 80
      node_port   = 30080   # Port exposé sur le noeud Minikube
    }

    type = "NodePort"
  }
}
