import json
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from api.database import get_db
from api.models import Task
from api.queue import publish_message

router = APIRouter()


@router.get("/tasks")
def get_tasks(db: Session = Depends(get_db)):
    return db.query(Task).all()


@router.get("/tasks/{task_id}")
def get_task(task_id: str, db: Session = Depends(get_db)):
    task = db.query(Task).filter(Task.task_id == task_id).first()
    if not task:
        raise HTTPException(status_code=404, detail="Task not found")
    return task


@router.post("/tasks", status_code=202)
def create_task(db: Session = Depends(get_db)):
    task = Task()
    db.add(task)
    db.commit()
    db.refresh(task)
    publish_message("post_queue", json.dumps({"task_id": task.task_id}))
    return {"taskId": task.task_id, "status": "PENDING"}


@router.put("/tasks/{task_id}")
def update_task(task_id: str, db: Session = Depends(get_db)):
    task = db.query(Task).filter(Task.task_id == task_id).first()
    if not task:
        raise HTTPException(status_code=404, detail="Task not found")
    task.status = "UPDATED"
    db.commit()
    db.refresh(task)
    return task


@router.delete("/tasks/{task_id}", status_code=202)
def delete_task(task_id: str, db: Session = Depends(get_db)):
    task = db.query(Task).filter(Task.task_id == task_id).first()
    if not task:
        raise HTTPException(status_code=404, detail="Task not found")
    task.status = "DELETING"
    db.commit()
    publish_message("delete_queue", json.dumps({"task_id": task_id}))
    return {"taskId": task_id, "status": "DELETING"}
