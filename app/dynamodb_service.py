
import boto3
from datetime import datetime, timezone
from uuid import uuid4


class DynamoDBService:

    def __init__(self, table=None, region="ap-south-1",
                 table_name="employee-portal-dev"):

        if table is not None:
            self.table = table
        else:
            dynamodb = boto3.resource(
                "dynamodb",
                region_name=region
            )
            self.table = dynamodb.Table(table_name)

    def create_employee(
        self,
        name,
        designation,
        company,
        city
    ):
        employee = {
            "employee_id": str(uuid4()),
            "name": name,
            "designation": designation,
            "company": company,
            "city": city,
            "created_at": datetime.now(
                timezone.utc
            ).isoformat()
        }

        self.table.put_item(Item=employee)

        return employee

    def get_all_employees(self):
        response = self.table.scan()

        employees = response.get("Items", [])

        while "LastEvaluatedKey" in response:
            response = self.table.scan(
                ExclusiveStartKey=response["LastEvaluatedKey"]
            )
            employees.extend(response.get("Items", []))

        return sorted(
            employees,
            key=lambda item: item.get("created_at", ""),
            reverse=True
        )

    def get_employee_by_id(self, employee_id):
        response = self.table.get_item(
            Key={
                "employee_id": employee_id
            }
        )

        return response.get("Item")
