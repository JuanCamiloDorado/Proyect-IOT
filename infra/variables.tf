variable "aws_region" {
  default = "us-east-1"
}

variable "ami_id" {
  description = "AMI Amazon Linux 2023"
  default     = "ami-02dfbd4ff395f2a1b"
}

variable "instance_type" {
  default = "t3.micro"
}

variable "key_name" {
  description = "Key pair name in AWS"
  default     = "callanor2026_02"
}

variable "vpc_id" {
  description = "VPC ID from Learner Lab"
  default     = "vpc-04182cca7699596a2"
}

variable "subnet_id" {
  description = "Subnet ID for EC2 instances"
  default     = "subnet-065e8b30cff0a381e"
}
