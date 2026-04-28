provider "aws" {
  region = var.aws_region
}

# Obtener subnets disponibles en la VPC (el ALB necesita minimo 2 AZs)
data "aws_subnets" "available" {
  filter {
    name   = "vpc-id"
    values = [var.vpc_id]
  }
}

# ─── Security Groups ──────────────────────────────────────────────────────────

resource "aws_security_group" "alb_sg" {
  name        = "project-alb-sg"
  description = "Allow HTTP inbound for ALB"
  vpc_id      = var.vpc_id

  ingress {
    description = "HTTP from anywhere"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "project-alb-sg" }
}

resource "aws_security_group" "api_sg" {
  name        = "project-api-sg"
  description = "Allow SSH and API port"
  vpc_id      = var.vpc_id

  ingress {
    description = "SSH from anywhere"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description     = "API port from ALB"
    from_port       = 8000
    to_port         = 8000
    protocol        = "tcp"
    security_groups = [aws_security_group.alb_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "project-api-sg" }
}

resource "aws_security_group" "rabbitmq_sg" {
  name        = "project-rabbitmq-sg"
  description = "Allow RabbitMQ ports"
  vpc_id      = var.vpc_id

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "AMQP"
    from_port   = 5672
    to_port     = 5672
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "RabbitMQ Management UI"
    from_port   = 15672
    to_port     = 15672
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "project-rabbitmq-sg" }
}

resource "aws_security_group" "postgres_sg" {
  name        = "project-postgres-sg"
  description = "Allow PostgreSQL port"
  vpc_id      = var.vpc_id

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "PostgreSQL"
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "project-postgres-sg" }
}

resource "aws_security_group" "worker_sg" {
  name        = "project-worker-sg"
  description = "Allow SSH for workers"
  vpc_id      = var.vpc_id

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "project-worker-sg" }
}

# ─── EC2 Instances ────────────────────────────────────────────────────────────

resource "aws_instance" "rabbitmq" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  key_name               = var.key_name
  subnet_id              = var.subnet_id
  vpc_security_group_ids = [aws_security_group.rabbitmq_sg.id]
  iam_instance_profile   = "LabInstanceProfile"
  user_data              = file("${path.module}/install_rabbitmq.sh")

  tags = {
    Name = "RabbitMQ-Server"
    Role = "MessageBroker"
  }
}

resource "aws_instance" "postgres" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  key_name               = var.key_name
  subnet_id              = var.subnet_id
  vpc_security_group_ids = [aws_security_group.postgres_sg.id]
  iam_instance_profile   = "LabInstanceProfile"
  user_data              = file("${path.module}/install_postgres.sh")

  tags = {
    Name = "Postgres-Server"
    Role = "Database"
  }
}

resource "aws_instance" "api" {
  count                  = 2
  ami                    = var.ami_id
  instance_type          = var.instance_type
  key_name               = var.key_name
  subnet_id              = var.subnet_id
  vpc_security_group_ids = [aws_security_group.api_sg.id]
  iam_instance_profile   = "LabInstanceProfile"
  user_data              = file("${path.module}/install_api.sh")

  tags = {
    Name = "API-Server-${count.index + 1}"
    Role = "BackendAPI"
  }
}

resource "aws_instance" "consumer_post" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  key_name               = var.key_name
  subnet_id              = var.subnet_id
  vpc_security_group_ids = [aws_security_group.worker_sg.id]
  iam_instance_profile   = "LabInstanceProfile"
  user_data              = file("${path.module}/install_consumer_post.sh")

  tags = {
    Name = "Consumer-Post"
    Role = "AsyncWorker"
  }
}

resource "aws_instance" "worker_delete" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  key_name               = var.key_name
  subnet_id              = var.subnet_id
  vpc_security_group_ids = [aws_security_group.worker_sg.id]
  iam_instance_profile   = "LabInstanceProfile"
  user_data              = file("${path.module}/install_worker_delete.sh")

  tags = {
    Name = "Worker-Delete"
    Role = "AsyncWorker"
  }
}

# ─── SSM Parameter Store ──────────────────────────────────────────────────────

resource "aws_ssm_parameter" "rabbitmq_ip" {
  name        = "/project/rabbitmq/ip"
  type        = "String"
  value       = aws_instance.rabbitmq.public_ip
  description = "Public IP for RabbitMQ Server"
}

resource "aws_ssm_parameter" "db_ip" {
  name        = "/project/db/ip"
  type        = "String"
  value       = aws_instance.postgres.public_ip
  description = "Public IP for PostgreSQL Server"
}

# ─── Application Load Balancer ────────────────────────────────────────────────

resource "aws_lb_target_group" "tg" {
  name     = "project-api-tg"
  port     = 8000
  protocol = "HTTP"
  vpc_id   = var.vpc_id

  health_check {
    path                = "/health"
    port                = "8000"
    interval            = 10
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }
}

resource "aws_lb_target_group_attachment" "api" {
  count            = 2
  target_group_arn = aws_lb_target_group.tg.arn
  target_id        = aws_instance.api[count.index].id
  port             = 8000
}

resource "aws_lb" "alb" {
  name               = "project-api-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_sg.id]
  subnets            = data.aws_subnets.available.ids

  tags = { Name = "Project-ALB" }
}

resource "aws_lb_listener" "alb_listener" {
  load_balancer_arn = aws_lb.alb.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tg.arn
  }
}

# ─── ALB DNS en Parameter Store ───────────────────────────────────────────────

resource "aws_ssm_parameter" "alb_dns" {
  name        = "/project/alb/dns"
  type        = "String"
  value       = aws_lb.alb.dns_name
  description = "DNS of the Application Load Balancer"
}
