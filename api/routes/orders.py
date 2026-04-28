from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from api.database import get_db
from api.models import Order

router = APIRouter()


@router.get("/orders")
def get_orders(db: Session = Depends(get_db)):
    return db.query(Order).all()
