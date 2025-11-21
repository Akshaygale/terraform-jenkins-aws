# Create VPC
resource "aws_vpc" "demo" {
  cidr_block = "10.0.0.0/16"
  tags = { Name = "demo-vpc" }
}

# Create Subnet
resource "aws_subnet" "public" {
  vpc_id     = aws_vpc.demo.id
  cidr_block = "10.0.1.0/24"
  availability_zone = "ap-south-1a"
  tags = { Name = "public-subnet" }
}

# Security group: allow SSH & HTTP
resource "aws_security_group" "web_sg" {
  name   = "web-sg"
  vpc_id = aws_vpc.demo.id

  ingress {
    from_port = 22
    to_port   = 22
    protocol  = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port = 80
    to_port   = 80
    protocol  = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Fetch latest Amazon Linux 2 AMI
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]
}

# Create EC2 instance
resource "aws_instance" "server" {
  ami           = data.aws_ami.amazon_linux.id
  instance_type = var.instance_type
  subnet_id     = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.web_sg.id]

  user_data = <<EOF
#!/bin/bash
yum update -y
yum install httpd -y
systemctl enable httpd
systemctl start httpd
echo "<h1>Deployed with Jenkins + Terraform</h1>" > /var/www/html/index.html
EOF

  tags = { Name = "jenkins-terraform-server" }
}
