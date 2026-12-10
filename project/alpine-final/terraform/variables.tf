variable "project_id" {
  description = "Google Cloud project ID"
  type        = string
}

variable "region" {
  description = "Google Cloud deployment region"
  type        = string
  default     = "europe-west3"
}

variable "raw_bucket_name" {
  description = "Existing Cloud Storage raw event archive bucket"
  type        = string
}

variable "container_image" {
  description = "Previously built Alpine processor container image"
  type        = string
}

variable "subnet_cidr" {
  description = "Alpine Outdoor VPC subnet IP range"
  type        = string
  default     = "10.72.0.0/26"
}
