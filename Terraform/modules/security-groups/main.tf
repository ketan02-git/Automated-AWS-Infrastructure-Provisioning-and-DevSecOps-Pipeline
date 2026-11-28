
resource "aws_security_group" "eks_cluster" {
  name        = "${var.project_name}-eks-cluster-sg"
  description = "Additional security group for EKS cluster"
  vpc_id      = var.vpc_id

  tags = {
    Name = "${var.project_name}-eks-cluster-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "eks_api" {
  security_group_id = aws_security_group.eks_cluster.id

  description = "Allow Kubernetes API traffic from VPC"

  cidr_ipv4 = var.vpc_cidr

  from_port = 443
  to_port   = 443

  ip_protocol = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "eks_all" {
  security_group_id = aws_security_group.eks_cluster.id

  description = "Allow outbound traffic"

  cidr_ipv4 = "0.0.0.0/0"

  ip_protocol = "-1"
}
