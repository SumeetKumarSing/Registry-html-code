provider "aws" {
  region = "eu-central-1"
}


resource "aws_security_group" "my-new-sg" {
  name        = "my-new-sg"
  description = "My new security group for Git-server, Jenkins-server and Tomcat-server"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 8080
    to_port     = 9000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = -1
    cidr_blocks = ["0.0.0.0/0"]
  }

}


resource "aws_instance" "main-git" {
  ami                    = "ami-0abe96a6773a37eb1"
  instance_type          = "t2.micro"
  key_name               = "19march"
  vpc_security_group_ids = [aws_security_group.my-new-sg.id]
  root_block_device {
    volume_size = 8
    volume_type = "gp3"
  }
  tags = {
    Name = "Main-Git"
  }

}


resource "aws_instance" "main-jenkins" {
  ami                    = "ami-0abe96a6773a37eb1"
  instance_type          = "t2.medium"
  key_name               = "19march"
  vpc_security_group_ids = [aws_security_group.my-new-sg.id]
  root_block_device {
    volume_size = 30
    volume_type = "gp3"
  }
  tags = {
    Name = "Main-Jenkins"
  }

}

resource "aws_eip" "jenkins_eip" {
  domain = "vpc"
}

# Associating the Elastic IP with the Jenkins Server
resource "aws_eip_association" "my_eip_association-jenkins01" {
  instance_id   = aws_instance.main-jenkins.id
  allocation_id = aws_eip.jenkins_eip.id
}

resource "aws_instance" "main-docker" {
  ami                    = "ami-0abe96a6773a37eb1"
  instance_type          = "t2.micro"
  key_name               = "19march"
  vpc_security_group_ids = [aws_security_group.my-new-sg.id]
  root_block_device {
    volume_size = 8
    volume_type = "gp3"
  }
  tags = {
    Name = "Main-Docker"
  }

}

output "jenkins_public_ip" {
  value = aws_eip.jenkins_eip.public_ip
}

output "git_public_ip" {
  value = aws_instance.main-git.public_ip
}


output "docker_public_ip" {
  value = aws_instance.main-docker.public_ip
}