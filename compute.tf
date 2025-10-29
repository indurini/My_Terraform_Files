
# 1. Production Environment Instance 1 (web1)
resource "aws_instance" "web1" {
  ami             = "ami-0440d3b780d96b29d"
  instance_type   = "t3.micro"
  subnet_id       = aws_subnet.main_a.id
  # Uses the Application Servers Security Group
  vpc_security_group_ids = [aws_security_group.app_servers_sg.id] 
  key_name        = var.key_name
  tags = { 
    Name = "Production_Env1" 
  }
}

# 2. Production Environment Instance 2 (web2)
resource "aws_instance" "web2" {
  ami             = "ami-0440d3b780d96b29d"
  instance_type   = "t3.medium"
  subnet_id       = aws_subnet.main_b.id
  # Uses the Application Servers Security Group
  vpc_security_group_ids = [aws_security_group.app_servers_sg.id]
  key_name        = var.key_name
  tags = { 
    Name = "Production_Env2" 
  }
}

# 3. Jenkins Controller
resource "aws_instance" "jenkins" {
  ami             = "ami-0440d3b780d96b29d"
  instance_type   = "t3.medium"
  subnet_id       = aws_subnet.main_a.id
  # Uses the specific Jenkins Security Group
  vpc_security_group_ids = [aws_security_group.jenkins_sg.id]
  key_name        = var.key_name
  # CRITICAL: References the jenkins_install.sh script inside the 'scripts/' folder
  user_data       = file("scripts/jenkins_install.sh")
  tags = { 
    Name = "JenkinsController" 
  }
}

# 4. Testing Environment
resource "aws_instance" "testing" {
  ami             = "ami-0440d3b780d96b29d"
  instance_type   = "t3.medium"
  subnet_id       = aws_subnet.main_b.id
  # Uses the Application Servers Security Group
  vpc_security_group_ids = [aws_security_group.app_servers_sg.id]
  key_name        = var.key_name
  tags = { 
    Name = "Testing_Env" 
  }
}

# 5. Staging Environment
resource "aws_instance" "staging" {
  ami             = "ami-0440d3b780d96b29d"
  instance_type   = "t3.medium"
  subnet_id       = aws_subnet.main_a.id
  # Uses the Application Servers Security Group
  vpc_security_group_ids = [aws_security_group.app_servers_sg.id]
  key_name        = var.key_name
  tags = { 
    Name = "Staging_Env" 
  }
}

# 6. Jenkins Permanent Agent
resource "aws_instance" "jenkins_permanent_agent" {
  ami             = "ami-0440d3b780d96b29d"
  instance_type   = "t3.medium"
  subnet_id       = aws_subnet.main_a.id
  # Uses the specific Jenkins Security Group
  vpc_security_group_ids = [aws_security_group.jenkins_sg.id]
  key_name        = var.key_name
  tags = { 
    Name = "JenkinsPermanentAgent" 
  }
}


