data "aws_ssm_parameter" "amazon_linux_2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

resource "aws_security_group" "web" {
  name        = "${var.project_name}-web-sg"
  description = "Allow HTTP traffic"
  vpc_id      = var.vpc_id

  tags = {
    Name    = "${var.project_name}-web-sg"
    Project = var.project_name
    Env     = var.environment
  }
}

resource "aws_vpc_security_group_ingress_rule" "allow_http" {
  security_group_id = aws_security_group.web.id

  cidr_ipv4   = "0.0.0.0/0"
  from_port   = 80
  ip_protocol = "tcp"
  to_port     = 80
}

resource "aws_vpc_security_group_egress_rule" "allow_all_outbound" {
  security_group_id = aws_security_group.web.id

  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = "-1"
}

resource "aws_instance" "web" {
  ami                         = data.aws_ssm_parameter.amazon_linux_2023.value
  instance_type               = var.instance_type
  subnet_id                   = var.public_subnet_id
  vpc_security_group_ids      = [aws_security_group.web.id]
  associate_public_ip_address = true

  user_data_replace_on_change = true

  user_data = <<-EOF
    #!/bin/bash
    dnf update -y
    dnf install -y nginx
    systemctl enable nginx
    systemctl start nginx

    cat > /usr/share/nginx/html/index.html <<'HTML'
    <!DOCTYPE html>
    <html>
    <head>
      <title>Terraform Module Practice</title>
      <style>
        body {
          font-family: Arial, sans-serif;
          background: #0f172a;
          color: white;
          text-align: center;
          padding-top: 100px;
        }
        .box {
          background: #1e293b;
          padding: 40px;
          border-radius: 14px;
          width: 60%;
          margin: auto;
        }
        h1 {
          color: #22c55e;
        }
      </style>
    </head>
    <body>
      <div class="box">
        <h1>Hello Arsal!</h1>
        <h2>This EC2 was created using Terraform Modules</h2>
        <p>VPC module + EC2 module = production-style Terraform structure.</p>
      </div>
    </body>
    </html>
    HTML
  EOF

  tags = {
    Name    = "${var.project_name}-web-server"
    Project = var.project_name
    Env     = var.environment
  }
}
