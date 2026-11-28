
output "table_name" {
  value = aws_dynamodb_table.employee.name
}

output "table_arn" {
  value = aws_dynamodb_table.employee.arn
}

output "table_id" {
  value = aws_dynamodb_table.employee.id
}
