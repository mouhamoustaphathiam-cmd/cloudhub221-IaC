data "aws_ami" "image_ec2" {
  owners      = ["amazon"]
  most_recent = true

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_security_group" "web_sg" {
  name = "cloudhub221-web-sg"
  dynamic "ingress" {
    for_each = var.regles_entrantes
    content {
      description = ingress.value.description
      from_port   = ingress.value.port
      to_port     = ingress.value.port
      protocol    = "tcp"
      cidr_blocks = [ingress.value.cidr]
    }
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

}


resource "aws_instance" "serveur_web" {
  ami                    = data.aws_ami.image_ec2.id
  instance_type          = "t3.micro"
  vpc_security_group_ids = [aws_security_group.web_sg.id]
  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_protocol_ipv6          = "disabled"
    http_put_response_hop_limit = 1
  }
  tags = {
    Name = "cloudhub221-web${var.env-deploie}"
  }
  user_data = templatefile("${path.module}/user_data.sh.tfpl",
  { environnement = var.env-deploie })
}   