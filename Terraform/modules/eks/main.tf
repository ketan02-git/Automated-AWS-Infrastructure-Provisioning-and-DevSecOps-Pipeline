
# EKS Cluster

resource "aws_eks_cluster" "main" {
  name     = var.cluster_name
  role_arn = var.cluster_role_arn

  version = var.kubernetes_version

  vpc_config {
    subnet_ids = var.private_subnet_ids

    security_group_ids = [
      var.cluster_security_group_id
    ]

    endpoint_private_access = true
    endpoint_public_access  = true

    public_access_cidrs = var.public_access_cidrs
  }

  access_config {
    authentication_mode = "API"

    bootstrap_cluster_creator_admin_permissions = true
  }

  enabled_cluster_log_types = [
    "api",
    "audit",
    "authenticator",
    "controllerManager",
    "scheduler"
  ]

  tags = {
    Name = var.cluster_name
  }
}

# EKS Managed Node Group

resource "aws_eks_node_group" "main" {
  cluster_name = aws_eks_cluster.main.name

  node_group_name = "${var.project_name}-managed-nodes"

  node_role_arn = var.node_role_arn

  subnet_ids = var.private_subnet_ids

  instance_types = var.node_instance_types

  capacity_type = "ON_DEMAND"

  scaling_config {
    desired_size = var.node_desired_size
    min_size     = var.node_min_size
    max_size     = var.node_max_size
  }

  update_config {
    max_unavailable = 1
  }

  depends_on = [
    aws_eks_cluster.main
  ]

  tags = {
    Name = "${var.project_name}-worker-nodes"
  }
}

# EKS OIDC Certificate

data "tls_certificate" "eks" {
  url = aws_eks_cluster.main.identity[0].oidc[0].issuer
}

# EKS OIDC Provider

resource "aws_iam_openid_connect_provider" "eks" {
  url = aws_eks_cluster.main.identity[0].oidc[0].issuer

  client_id_list = [
    "sts.amazonaws.com"
  ]

  thumbprint_list = [
    data.tls_certificate.eks.certificates[0].sha1_fingerprint
  ]
}

# OIDC Issuer

locals {
  oidc_issuer = replace(
    aws_iam_openid_connect_provider.eks.url,
    "https://",
    ""
  )
}

# Application IAM Trust Policy

data "aws_iam_policy_document" "app_trust" {
  statement {
    effect = "Allow"

    actions = [
      "sts:AssumeRoleWithWebIdentity"
    ]

    principals {
      type = "Federated"

      identifiers = [
        aws_iam_openid_connect_provider.eks.arn
      ]
    }

    condition {
      test = "StringEquals"

      variable = "${local.oidc_issuer}:sub"

      values = [
        "system:serviceaccount:${var.app_namespace}:${var.app_service_account}"
      ]
    }

    condition {
      test = "StringEquals"

      variable = "${local.oidc_issuer}:aud"

      values = [
        "sts.amazonaws.com"
      ]
    }
  }
}

# Application IAM Role

resource "aws_iam_role" "employee_app" {
  name = "${var.project_name}-application-role"

  assume_role_policy = data.aws_iam_policy_document.app_trust.json
}

# Application DynamoDB Policy

resource "aws_iam_policy" "dynamodb_access" {
  name = "${var.project_name}-dynamodb-access"

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Action = [
          "dynamodb:DescribeTable",
          "dynamodb:GetItem",
          "dynamodb:PutItem",
          "dynamodb:UpdateItem",
          "dynamodb:DeleteItem",
          "dynamodb:Query",
          "dynamodb:Scan"
        ]

        Resource = [
          var.dynamodb_table_arn,
          "${var.dynamodb_table_arn}/index/*"
        ]
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "app_dynamodb" {
  role = aws_iam_role.employee_app.name

  policy_arn = aws_iam_policy.dynamodb_access.arn
}
