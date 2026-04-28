import json
import boto3
import pika
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from api.models import Task, Order


def get_ip(param):
    ssm = boto3.client("ssm", region_name="us-east-1")
    return ssm.get_parameter(Name=param)["Parameter"]["Value"]


db_ip = get_ip("/project/db/ip")
rabbitmq_ip = get_ip("/project/rabbitmq/ip")

engine = create_engine(f"postgresql://admin:password@{db_ip}:5432/projectdb")
Session = sessionmaker(bind=engine)


def callback(ch, method, properties, body):
    data = json.loads(body)
    task_id = data["task_id"]
    db = Session()
    task = db.query(Task).filter(Task.task_id == task_id).first()
    if task:
        order = Order(task_id=task_id)
        db.add(order)
        task.status = "DONE"
        db.commit()
    db.close()
    ch.basic_ack(delivery_tag=method.delivery_tag)


connection = pika.BlockingConnection(pika.ConnectionParameters(host=rabbitmq_ip))
channel = connection.channel()
channel.queue_declare(queue="post_queue", durable=True)
channel.basic_qos(prefetch_count=1)
channel.basic_consume(queue="post_queue", on_message_callback=callback)
print("Consumer POST esperando mensajes...")
channel.start_consuming()
