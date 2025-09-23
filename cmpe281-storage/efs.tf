
# create a fresh SSH key locally + in AWS
resource "tls_private_key" "ssh" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "ssh" {
  key_name   = "efs-lab-key"
  public_key = tls_private_key.ssh.public_key_openssh
}

# save the private key to a file next to your TF code
resource "local_file" "pem" {
  filename        = "${path.module}/efs-lab-key.pem"
  content         = tls_private_key.ssh.private_key_pem
  file_permission = "0400"
}

## Adding default vpc and subnets
data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "example" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }


}

locals {
  instance_subnets = slice(data.aws_subnets.example.ids, 0, 2)
}

## Creating EFS_Filesystem
resource "aws_efs_file_system" "this" {

  creation_token = "efs_file_system"
  encrypted      = true
  tags = {
    Name = "EfsFileSystem"
  }
}

## Mounting EFS_Target
resource "aws_efs_mount_target" "mt" {
  for_each = toset(data.aws_subnets.example.ids)

  file_system_id = aws_efs_file_system.this.id
  subnet_id      = each.value
security_groups = [aws_security_group.efs.id]
}


### To fetch my ami
data "aws_ami" "example" {
  most_recent = true
  owners      = ["amazon"] # Official Amazon AMIs

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"] # Pattern for Amazon Linux 2 AMI
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

## Creating EC2 Instance 1 & 2
resource "aws_instance" "instance1" {

  ami           = data.aws_ami.example.id
  instance_type = "t3.micro"
  subnet_id     = local.instance_subnets[0]
  vpc_security_group_ids = [aws_security_group.ec2.id]
  key_name = aws_key_pair.ssh.key_name
  tags = {
    Name = "MyInstance1"
  }

}

resource "aws_instance" "instance2" {

  ami           = data.aws_ami.example.id
  instance_type = "t3.micro"
  subnet_id     = local.instance_subnets[1]

  vpc_security_group_ids = [aws_security_group.ec2.id]
  key_name = aws_key_pair.ssh.key_name
  tags = {
    Name = "MyInstance2"
  }

}


## Creating security group for EC2
resource "aws_security_group" "ec2" {

  name        = "ec2-instance-sg"
  description = "Security group for EC2 instances"
  vpc_id      = data.aws_vpc.default.id

  ingress {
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

  tags = {
    Name = "EC2-Security-Group"
  }

}

## Creating security group for EFS
resource "aws_security_group" "efs" {

  name        = "efs-mount-target-sg"
  description = "Security group for EFS mount targets"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    from_port       = 2049
    to_port         = 2049
    protocol        = "tcp"
    security_groups = [aws_security_group.ec2.id] # Allow access from the EC2 security group
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "EFS-Security-Group"
  }

}







