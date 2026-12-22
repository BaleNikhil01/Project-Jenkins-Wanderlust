resource "aws_key_pair" "ssh" {
  key_name   = "terra-key"
  public_key = file(pathexpand("~/.ssh/terra-key.pub"))
}

resource "aws_default_vpc" "default" {

}

resource "aws_default_subnet" "default" {
  availability_zone = "ap-south-1c"
}

resource "aws_security_group" "default" {
  name   = "my_security"
  vpc_id = aws_default_vpc.default.id

  ingress {
    description = "allows ssh"
    protocol    = "tcp"
    from_port   = 22
    to_port     = 22
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "allows http trafiic"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "allows https trafiic"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "allows SMTP trafiic"
    from_port   = 25
    to_port     = 25
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }


  ingress {
    description = "allows SMTPS trafiic  SMTPS - SMTP through apps"
    from_port   = 465
    to_port     = 465
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "allows node port trafiic"
    from_port   = 30000
    to_port     = 32767
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "opens redis 6379 jenkins 8080  k8s 6443  ports"
    from_port   = 3000
    to_port     = 10000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    description = "allow all outgoing traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "my_security"
  }
}

resource "aws_instance" "test_instance" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  key_name               = aws_key_pair.ssh.key_name
  vpc_security_group_ids = [aws_security_group.default.id]
  subnet_id = aws_default_subnet.default.id
  tags = {
    Name = "Jenkins_Wanderlust_Master"
  }
  root_block_device {
    volume_size = 30
    volume_type = "gp3"
  }
}
