variable "replicas" {
  type        = number
  default     = 2
}

variable "httpbin_image" {
  type        = string
  default     = "kennethreitz/httpbin"
}

variable "container_port" {
  type        = number
  default     = 80
}
