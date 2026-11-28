
variable "project_name" {
  type        = string
  description = "Name of the project"
}

variable "environment" {
  type        = string
  description = "Deployment environment"
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR block for the VPC"

  validation {
    condition     = can(cidrnetmask(var.vpc_cidr))
    error_message = "Please provide a valid VPC CIDR block."
  }
}

variable "availability_zones" {
  type        = list(string)
  description = "Availability Zones used by the VPC"

  validation {
    condition = (
      length(var.availability_zones) >= 1 &&
      length(distinct(var.availability_zones)) == length(var.availability_zones)
    )

    error_message = "Provide at least one unique Availability Zone."
  }
}

variable "eks_cluster_name" {
  type        = string
  description = "Name of the EKS cluster"
}
