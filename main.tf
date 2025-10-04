terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 4.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.0"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.0"
    }
    tls = {
      source = "hashicorp/tls"
      version = "~> 3.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

data "aws_eks_cluster" "eks" {
  name = aws_eks_cluster.eks.name
}

data "aws_eks_cluster_auth" "eks" {
  name = aws_eks_cluster.eks.name
}

provider "kubernetes" {
  host                   = data.aws_eks_cluster.eks.endpoint
  cluster_ca_certificate = base64decode(data.aws_eks_cluster.eks.certificate_authority.0.data)
  token                  = data.aws_eks_cluster_auth.eks.token
}

provider "helm" {
  kubernetes {
    host                   = data.aws_eks_cluster.eks.endpoint
    cluster_ca_certificate = base64decode(data.aws_eks_cluster.eks.certificate_authority.0.data)
    token                  = data.aws_eks_cluster_auth.eks.token
  }
}

resource "kubernetes_namespace" "httpbin" {
  metadata {
    name = "httpbin"
  }
}

resource "kubernetes_deployment" "httpbin" {
  depends_on = [helm_release.alb_controller, kubernetes_namespace.httpbin]

  metadata {
    name      = "httpbin"
    namespace = kubernetes_namespace.httpbin.metadata.0.name
    labels = {
      app = "httpbin"
    }
  }

  spec {
    replicas = var.replicas

    selector {
      match_labels = {
        app = "httpbin"
      }
    }

    template {
      metadata {
        labels = {
          app = "httpbin"
        }
      }

      spec {
        container {
          image = var.httpbin_image
          name  = "httpbin"

          port {
            container_port = var.container_port
          }

          resources {
            requests = {
              cpu    = "100m"
              memory = "100Mi"
            }
            limits = {
              cpu    = "200m"
              memory = "200Mi"
            }
          }

          liveness_probe {
            http_get {
              path = "/status/200"
              port = var.container_port
            }
            initial_delay_seconds = 3
            period_seconds        = 3
          }

          readiness_probe {
            http_get {
              path = "/status/200"
              port = var.container_port
            }
            initial_delay_seconds = 3
            period_seconds        = 3
          }
        }

        affinity {
          pod_anti_affinity {
            required_during_scheduling_ignored_during_execution {
              label_selector {
                match_expressions {
                  key       = "app"
                  operator  = "In"
                  values    = ["httpbin"]
                }
              }
              topology_key = "kubernetes.io/hostname"
            }
          }
        }
      }
    }
  }
}

resource "kubernetes_service" "httpbin" {
  depends_on = [kubernetes_namespace.httpbin]

  metadata {
    name      = "httpbin"
    namespace = kubernetes_namespace.httpbin.metadata.0.name
  }
  spec {
    selector = {
      app = "httpbin"
    }
    port {
      port        = 80
      target_port = var.container_port
    }
    type = "NodePort"
  }
}

resource "kubernetes_ingress_v1" "httpbin" {
  depends_on = [kubernetes_namespace.httpbin]

  metadata {
    name      = "httpbin-ingress"
    namespace = kubernetes_namespace.httpbin.metadata.0.name
    annotations = {
      "kubernetes.io/ingress.class" = "alb"
      "alb.ingress.kubernetes.io/scheme" = "internet-facing"
    }
  }

  spec {
    rule {
      http {
        path {
          path = "/*"
          path_type = "ImplementationSpecific"
          backend {
            service {
              name = kubernetes_service.httpbin.metadata.0.name
              port {
                number = 80
              }
            }
          }
        }
      }
    }
  }
}