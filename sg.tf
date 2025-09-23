
### Create security group from lab1 for public instance Bastion SG

resource "aws_security_group" "allow_ssh_http" {
  name        = "allow_ssh_http"
  description = "Allow SSH inbound and all outbound"
  vpc_id      = module.vpc.vpc_id

  tags = { Name = "allow_ssh_http" }
}

resource "aws_vpc_security_group_ingress_rule" "allow_ssh_ipv4" {
  security_group_id = aws_security_group.allow_ssh_http.id
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
  cidr_ipv4         = "0.0.0.0/0"
}


# Allow all outbound (explicit egress)
resource "aws_vpc_security_group_egress_rule" "all_out_ipv4" {
  security_group_id = aws_security_group.allow_ssh_http.id
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}


### Create security group for EC2 with private subnets
resource "aws_security_group" "allow_icmp_sg" {
  name        = "allow-all-icmp-sg"
  description = "Security group to allow all ICMP traffic"
  vpc_id      = module.vpc.vpc_id # Replace with your VPC ID

  tags = {
    Name = "AllowAllICMP"
  }
}

resource "aws_security_group_rule" "allow_all_icmp_ingress" {
  type              = "ingress"
  from_port         = -1
  to_port           = -1
  protocol          = "icmp"
 # cidr_blocks       = ["0.0.0.0/0"] # Allows ICMP from anywhere
  source_security_group_id = aws_security_group.allow_ssh_http.id
  security_group_id = aws_security_group.allow_icmp_sg.id
  description       = "Allow all ICMP traffic from anywhere"
}



### Task 5 create a sg from bastion to private instance
resource "aws_security_group_rule" "allow_ssh_from_bastion" {
  type                     = "ingress"
  from_port                = 22
  to_port                  = 22
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.allow_ssh_http.id
  security_group_id        = aws_security_group.allow_icmp_sg.id
  description              = "Allow SSH from Bastion Host"
}
# Explicit egress for private SG
resource "aws_security_group_rule" "private_all_out" {
  type              = "egress"
  protocol          = "-1"
  from_port         = 0
  to_port           = 0
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.allow_icmp_sg.id
}