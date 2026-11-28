
resource "aws_dynamodb_table" "employee" {
  name = var.table_name

  billing_mode = "PAY_PER_REQUEST"

  hash_key = "employee_id"

  attribute {
    name = "employee_id"
    type = "S"
  }

  server_side_encryption {
    enabled = true
  }

  point_in_time_recovery {
    enabled = true
  }

  deletion_protection_enabled = var.deletion_protection_enabled

  tags = {
    Name = "${var.project_name}-employee-table"
  }
}
