import boto3
import pika


def get_rabbitmq_ip():
    ssm = boto3.client("ssm", region_name="us-east-1")
    return ssm.get_parameter(Name="/project/rabbitmq/ip")["Parameter"]["Value"]


def publish_message(queue_name: str, message: str):
    ip = get_rabbitmq_ip()
    connection = pika.BlockingConnection(pika.ConnectionParameters(host=ip))
    channel = connection.channel()
    channel.queue_declare(queue=queue_name, durable=True)
    channel.basic_publish(
        exchange="",
        routing_key=queue_name,
        body=message,
        properties=pika.BasicProperties(delivery_mode=2),
    )
    connection.close()
