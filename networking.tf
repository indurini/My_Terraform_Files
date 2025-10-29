
# 1. VPC (Virtual Private Cloud)
resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = {
    Name = "DevOpsProject-VPC"
  }
}

# 2. Subnets (Across two Availability Zones for High Availability)
resource "aws_subnet" "main_a" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = true
  tags = {
    Name = "Public Subnet A"
  }
}

resource "aws_subnet" "main_b" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "us-east-1b"
  map_public_ip_on_launch = true
  tags = {
    Name = "Public Subnet B"
  }
}

# 3. Internet Gateway
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name = "DevOps-IGW"
  }
}

# 4. Route Table and Association
resource "aws_route_table" "main" {
  vpc_id = aws_vpc.main.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }
  tags = {
    Name = "Public Route Table"
  }
}

resource "aws_route_table_association" "main_a_assoc" {
  subnet_id      = aws_subnet.main_a.id
  route_table_id = aws_route_table.main.id
}

resource "aws_route_table_association" "main_b_assoc" {
  subnet_id      = aws_subnet.main_b.id
  route_table_id = aws_route_table.main.id
}

# 5. Security Group for Jenkins Controller & Agents
resource "aws_security_group" "jenkins_sg" {
  name        = "jenkins-sg"
  description = "Allows SSH, Jenkins UI (8080), and Agent communication (50000)"
  vpc_id      = aws_vpc.main.id

  # SSH Access
  ingress { 
    from_port = 22
    to_port = 22
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"] 
  }
  
  # Jenkins Web UI
  ingress { 
    from_port = 8080
    to_port = 8080
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"] 
  }
  
  # Jenkins Agent/Controller Communication
  ingress {
    description = "Jenkins Agent Port"
    from_port   = 50000
    to_port     = 50000
    protocol    = "tcp"
    self        = true 
  }
  
  egress { 
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"] 
  }
}

# 6. Security Group for Web Application Environments (Testing, Staging, Production, Load Balancer)
resource "aws_security_group" "app_servers_sg" {
  name        = "app-servers-sg"
  description = "Allows HTTP (80) traffic"
  vpc_id      = aws_vpc.main.id

  # HTTP Web Traffic
  ingress { 
    from_port = 80
    to_port = 80
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"] 
  }

  # SSH Access
  ingress { 
    from_port = 22
    to_port = 22
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"] 
  }
  
  egress { 
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"] 
  }
}