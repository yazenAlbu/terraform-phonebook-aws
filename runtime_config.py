"""Read cloud secrets using the instance role. Local development uses the environment."""
import json
import os
from functools import lru_cache
from pathlib import Path
from time import monotonic

import pymysql

_cached_database = None
_refresh_at = 0.0


def load_coordinates():
    path = os.environ.get("PHONEBOOK_RUNTIME_CONFIG")
    if path:
        os.environ.update(json.loads(Path(path).read_text()))


@lru_cache(maxsize=1)
def secrets_client():
    import boto3
    return boto3.client("secretsmanager")


def read_secret(arn):
    response = secrets_client().get_secret_value(SecretId=arn)
    return json.loads(response["SecretString"])


def load_app_settings():
    arn = os.environ.get("APP_SECRET_ARN")
    if arn:
        settings = read_secret(arn)
        os.environ["APP_SECRET_KEY"] = settings["APP_SECRET_KEY"]
        os.environ["PHONEBOOK_WRITE_TOKEN"] = (
            settings.get("PHONEBOOK_WRITE_TOKEN", "")
            if os.environ.get("PHONEBOOK_ENABLE_CLOUD_WRITES") == "true" else ""
        )


def connect(options):
    global _cached_database, _refresh_at
    arn = os.environ.get("DB_SECRET_ARN")
    if not arn:
        return pymysql.connect(**options)
    for attempt in range(2):
        if _cached_database is None or monotonic() >= _refresh_at:
            _cached_database = read_secret(arn)
            _refresh_at = monotonic() + 60
        credentials = {"user": _cached_database["username"], "password": _cached_database["password"]}
        try:
            return pymysql.connect(**(options | credentials))
        except pymysql.err.OperationalError as error:
            if attempt or error.args[0] != 1045:
                raise
            _cached_database = None
