from fastapi import FastAPI
from api.routes.tasks import router as tasks_router
from api.routes.orders import router as orders_router

app = FastAPI(title="IoT Tasks API", version="1.0.0")

app.include_router(tasks_router)
app.include_router(orders_router)


@app.get("/health")
def health():
    return {"status": "ok"}
