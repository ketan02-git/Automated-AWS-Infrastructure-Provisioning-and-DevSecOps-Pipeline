
variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Project name"
  type        = string
  default     = "employee-portal"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "dev"
}

variable "vpc_cidr" {
  description = "VPC CIDR range"
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "Availability zones"
  type        = list(string)

  validation {
    condition     = length(var.availability_zones) == 2
    error_message = "Exactly two availability zones are required."
  }
}

variable "eks_cluster_name" {
  description = "EKS cluster name"
  type        = string
  default     = "employee-portal-eks"
}

variable "kubernetes_version" {
  description = "Supported EKS Kubernetes version"
  type        = string
}

variable "eks_public_access_cidrs" {
  description = "Trusted public IP addresses for EKS API access"
  type        = list(string)

  validation {
    condition = (
      length(var.eks_public_access_cidrs) > 0 &&
      alltrue([
        for cidr in var.eks_public_access_cidrs :
        can(cidrnetmask(cidr))
      ])
    )
    error_message = "Provide valid trusted CIDR ranges."
  }
}

variable "node_instance_types" {
  description = "EKS managed node instance types"
  type        = list(string)
  default     = ["t3.medium"]
}

variable "node_desired_size" {
  type    = number
  default = 2
}

variable "node_min_size" {
  type    = number
  default = 2
}

variable "node_max_size" {
  type    = number
  default = 4
}

variable "dynamodb_table_name" {
  description = "Employee DynamoDB table name"
  type        = string
  default     = "employee-portal-dev"
}

variable "dynamodb_deletion_protection" {
  description = "Protect DynamoDB table from accidental deletion"
  type        = bool
  default     = true
}

variable "app_namespace" {
  description = "Kubernetes application namespace"
  type        = string
  default     = "employee-portal"
}

variable "app_service_account" {
  description = "Application Kubernetes service account"
  type        = string
  default     = "employee-portal"
}
