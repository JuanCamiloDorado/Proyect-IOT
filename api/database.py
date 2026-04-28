import boto3
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from api.models import Base

_engine = None
_SessionLocal = None


def get_db_ip():
    ssm = boto3.client("ssm", region_name="us-east-1")
    return ssm.get_parameter(Name="/project/db/ip")["Parameter"]["Value"]


def get_engine():
    global _engine
    if _engine is None:
        ip = get_db_ip()
        url = f"postgresql://admin:password@{ip}:5432/projectdb"
        _engine = create_engine(url)
        Base.metadata.create_all(_engine)
    return _engine


def get_session_local():
    global _SessionLocal
    if _SessionLocal is None:
        _SessionLocal = sessionmaker(bind=get_engine())
    return _SessionLocal


def get_db():
    db = get_session_local()()
    try:
        yield db
    finally:
        db.close()
