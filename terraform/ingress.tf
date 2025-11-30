resource "kubernetes_ingress_v1" "notes_ingress" {
  metadata {
    name      = "notes-ingress"
    namespace = "notesapp"
    annotations = {
      "nginx.ingress.kubernetes.io/rewrite-target" = "/$2"
    }
  }

  spec {
    ingress_class_name = "nginx"

    rule {
      host = "notes.${var.minikube_ip}.nip.io"

      http {
        # Frontend
        path {
          path = "/"
          path_type = "Prefix"
          backend {
            service {
              name = kubernetes_service.notes_frontend.metadata[0].name
              port {
                number = 80
              }
            }
          }
        }

        # API
        path {
          path = "/api(/|$)(.*)"
          path_type = "ImplementationSpecific"
          backend {
            service {
              name = kubernetes_service.notes_api.metadata[0].name
              port {
                number = 5000
              }
            }
          }
        }
      }
    }
  }
}