


variable "key_name" {
  type    = string
  default = "efs-lab-key"
}


### Create public EC2 instance
resource "aws_instance" "public_instance" {
  ami           = "ami-0fb832921029d9dfc"
  instance_type = "t3.micro"
  subnet_id     = "subnet-0a7bb81e93f1d756a"
  vpc_security_group_ids = [aws_security_group.allow_ssh_http.id]
  key_name      =   var.key_name
  tags = {
    Name = "public-instance"
  }
}


### Elastic IP
resource "aws_eip" "example_eip" {
  domain = "vpc"
  tags = {
    Name = "ExampleEIP"
  }
}

### Associate EIP
resource "aws_eip_association" "example_eip_association" {
  instance_id   = aws_instance.public_instance.id
  allocation_id = aws_eip.example_eip.id
}

###Output block
output "public_instance_public_ip" {
  value=aws_eip.example_eip.public_ip
}

output "private_instance_private_ip" {
  value=aws_instance.private_instance.private_ip
}


#### Create instance in  private subnet
resource "aws_instance" "private_instance" {
  ami           = "ami-0fb832921029d9dfc"
  instance_type = "t3.micro"
  subnet_id     = "subnet-014a514f9e973340d"
  vpc_security_group_ids = [aws_security_group.allow_icmp_sg.id]
  key_name      =   var.key_name
  tags = {
    Name = "private-instance"
  }
}
