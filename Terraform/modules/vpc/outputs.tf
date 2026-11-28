
output "vpc_id" {
  value = aws_vpc.main.id
}

output "vpc_cidr" {
  value = aws_vpc.main.cidr_block
}

output "public_subnet_ids" {
  value = [
    for subnet in aws_subnet.public :
    subnet.id
  ]
}

output "private_subnet_ids" {
  value = [
    for subnet in aws_subnet.private :
    subnet.id
  ]
}

output "public_subnet_ids_by_az" {
  value = {
    for az, subnet in aws_subnet.public :
    az => subnet.id
  }
}

output "private_subnet_ids_by_az" {
  value = {
    for az, subnet in aws_subnet.private :
    az => subnet.id
  }
}

output "dynamodb_endpoint_id" {
  value = aws_vpc_endpoint.dynamodb.id
}

output "nat_gateway_ids" {
  value = [
    for nat in aws_nat_gateway.main :
    nat.id
  ]
}

output "nat_eip_addresses" {
  value = [
    for eip in aws_eip.nat :
    eip.public_ip
  ]
}
