
# import boto3
# from flask import Flask
# from app.config import Config
# from app.dynamodb_service import DynamoDBService


# def create_app(table=None):

#     app = Flask(__name__)

#     app.config.from_object(Config)

#     if table is not None:
#         app.db = DynamoDBService(table=table)

#     else:
#         session = boto3.Session(
#             profile_name="dev",
#             region_name=app.config["AWS_REGION"]
#         )

#         identity = session.client("sts").get_caller_identity()

#         app.logger.info(
#             "AWS authenticated successfully: %s",
#             identity["Arn"]
#         )

#         dynamodb = session.resource("dynamodb")

#         app.db = DynamoDBService(
#             table=dynamodb.Table(
#                 app.config["DYNAMODB_TABLE"]
#             )
#         )

#     from app.app import main

#     app.register_blueprint(main)

#     return app



import boto3
import os

from flask import Flask
from app.config import Config
from app.dynamodb_service import DynamoDBService


def create_app(table=None):

    app = Flask(__name__)

    app.config.from_object(Config)

    if table is not None:
        app.db = DynamoDBService(table=table)

    else:
        profile = os.getenv("AWS_PROFILE")

        session = boto3.Session(
            profile_name=profile if profile else None,
            region_name=app.config["AWS_REGION"]
        )

        dynamodb = session.resource("dynamodb")

        app.db = DynamoDBService(
            table=dynamodb.Table(
                app.config["DYNAMODB_TABLE"]
            )
        )

    from app.app import main

    app.register_blueprint(main)

    return app
