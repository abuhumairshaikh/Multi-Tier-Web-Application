# Creating Bastion Host in Public Subnet
resource "aws_instance" "bastion_host" {
    ami           = var.ami_id
    instance_type = var.instance_type
    subnet_id     = aws_subnet.public_subnet_1.id
    associate_public_ip_address = true
    key_name      = var.key_pair_name
    security_groups = [aws_security_group.bastion_sg.id]

    tags = {
        Name = "${var.project_name}-${var.environment}-bastion-host"
    }
}

# Creating app server in private subnet
resource "aws_instance" "app_server" {
    ami           = var.ami_id
    instance_type = var.instance_type
    subnet_id     = aws_subnet.private_subnet_1.id
    key_name      = var.key_pair_name
    security_groups = [aws_security_group.app_server_sg.id]

user_data = <<-EOF
                #!/bin/bash
                sudo yum update -y
                sudo yum install httpd git mariadb105 php-fpm php-mysqli -y
                sudo dnf install php php-cli php-fpm php-mysqlnd php-pdo php-json php-mbstring -y
                sudo systemctl start httpd
                sudo systemctl enable httpd
                cd /home/ec2-user/
                sudo git clone https://github.com/marukunal61/my-task-06.git
                cd my-task-06
                sudo mysql -h ${aws_db_instance.app_db.address} -u ${var.db_username} -p${var.db_password} ${var.db_name} < init.sql
                sudo cp -r * /var/www/html/
                sudo sed -i 's/RDS_ENDPOINT/${aws_db_instance.app_db.address}/' /var/www/html/config.php
                sudo sed -i 's/admin/${var.db_username}/' /var/www/html/config.php
                sudo sed -i 's/StrongPassword123/${var.db_password}/' /var/www/html/config.php
                sudo systemctl restart httpd
            EOF

    tags = {
        Name = "${var.project_name}-${var.environment}-app-server"
    }
}

