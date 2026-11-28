
# VPC MODULE

module "vpc" {
  source = "../../modules/vpc"

  project_name = var.project_name
  environment  = var.environment

  vpc_cidr = var.vpc_cidr

  availability_zones = var.availability_zones

  eks_cluster_name = var.eks_cluster_name
}

# SECURITY GROUP MODULE

module "security_groups" {
  source = "../../modules/security-groups"

  project_name = var.project_name

  vpc_id = module.vpc.vpc_id

  vpc_cidr = var.vpc_cidr
}

# IAM MODULE

module "iam" {
  source = "../../modules/iam"

  project_name = var.project_name
}

# ECR MODULE

module "ecr" {
  source = "../../modules/ecr"

  project_name = var.project_name
}

# DYNAMODB MODULE

module "dynamodb" {
  source = "../../modules/dynamodb"

  project_name = var.project_name

  table_name = var.dynamodb_table_name

  deletion_protection_enabled = var.dynamodb_deletion_protection
}

# EKS MODULE

module "eks" {
  source = "../../modules/eks"

  project_name = var.project_name

  cluster_name = var.eks_cluster_name

  kubernetes_version = var.kubernetes_version

  private_subnet_ids = module.vpc.private_subnet_ids

  cluster_role_arn = module.iam.eks_cluster_role_arn

  node_role_arn = module.iam.eks_node_role_arn

  cluster_security_group_id = module.security_groups.eks_cluster_security_group_id

  public_access_cidrs = var.eks_public_access_cidrs

  node_instance_types = var.node_instance_types

  node_desired_size = var.node_desired_size

  node_min_size = var.node_min_size

  node_max_size = var.node_max_size

  dynamodb_table_arn = module.dynamodb.table_arn

  app_namespace = var.app_namespace

  app_service_account = var.app_service_account
}
