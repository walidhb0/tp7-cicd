resource "kubernetes_namespace_v1" "app" {
  metadata {
    name = "tf"
  }
}

resource "kubernetes_deployment_v1" "web" {
  metadata {
    name      = "web"
    namespace = kubernetes_namespace_v1.app.metadata[0].name
  }

  spec {
    replicas = 3

    selector {
      match_labels = {
        app = "web"
      }
    }

    template {
      metadata {
        labels = {
          app = "web"
        }
      }

      spec {
        container {
          name = "web"

          # Image nginx conçue pour fonctionner sans root
          image = "nginxinc/nginx-unprivileged:alpine"

          port {
            container_port = 8080
          }

          security_context {
            run_as_non_root            = true
            run_as_user                = 101
            run_as_group               = 101
            privileged                 = false
            allow_privilege_escalation = false

            capabilities {
              drop = ["ALL"]
            }
          }
        }
      }
    }
  }
}

resource "kubernetes_service_v1" "web" {
  metadata {
    name      = "web"
    namespace = kubernetes_namespace_v1.app.metadata[0].name
  }

  spec {
    selector = {
      app = "web"
    }

    type = "NodePort"

    port {
      port        = 80
      target_port = 8080
    }
  }
}
