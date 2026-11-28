
import os
from dotenv import load_dotenv

load_dotenv()


class Config:
    SECRET_KEY = os.getenv(
        "SECRET_KEY",
        "dev-only-change-this-secret"
    )

    AWS_REGION = os.getenv(
        "AWS_REGION",
        "ap-south-1"
    )

    DYNAMODB_TABLE = os.getenv(
        "DYNAMODB_TABLE",
        "employee-portal-dev"
    )
