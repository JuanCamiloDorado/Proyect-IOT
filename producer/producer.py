import time
import random
import boto3
import requests


def get_alb_dns():
    ssm = boto3.client("ssm", region_name="us-east-1")
    return ssm.get_parameter(Name="/project/alb/dns")["Parameter"]["Value"]


def main():
    alb_dns = get_alb_dns()
    base_url = f"http://{alb_dns}"
    print(f"Productor iniciado → {base_url}")

    while True:
        response = requests.post(f"{base_url}/tasks")
        if response.status_code == 202:
            task_id = response.json()["taskId"]
            print(f"✅ Task creada: {task_id}")
        else:
            print(f"❌ Error: {response.status_code}")
        time.sleep(random.uniform(1, 3))


if __name__ == "__main__":
    main()
