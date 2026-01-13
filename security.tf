# Creating ALB Security Group
resource "aws_security_group" "alb_sg" {
    name        = "${var.project_name}-${var.environment}-alb-sg"
    description = "Security group for ALB"
    vpc_id      = aws_vpc.project_vpc.id

    ingress {
        description      = "Allow HTTP from anywhere"
        from_port        = 80
        to_port          = 80
        protocol         = "tcp"
        cidr_blocks      = ["0.0.0.0/0"]
    }   
    ingress {
        description      = "Allow HTTPS from anywhere"
        from_port        = 443
        to_port          = 443
        protocol         = "tcp"
        cidr_blocks      = ["0.0.0.0/0"]
    }
    egress {
        description      = "Allow all outbound traffic"
        from_port        = 0
        to_port          = 0
        protocol         = "-1"
        cidr_blocks      = ["0.0.0.0/0"]
    }
    tags = {
        Name = "${var.project_name}-${var.environment}-alb-sg"
    }
}

# Creating app server or private EC2 Security Group
resource "aws_security_group" "app_server_sg" {
    name        = "${var.project_name}-${var.environment}-app-server-sg"
    description = "Security group for App Server"
    vpc_id      = aws_vpc.project_vpc.id

    ingress {
        description      = "Allow HTTP from ALB"
        from_port        = 80
        to_port          = 80
        protocol         = "tcp"
        security_groups  = [aws_security_group.alb_sg.id]
    }   
    ingress {
        description      = "Allow SSH from Bastion Host"
        from_port        = 22
        to_port          = 22
        protocol         = "tcp"
        security_groups  = [aws_security_group.bastion_sg.id]
    }
    ingress {
        description      = "Allow HTTPS from ALB"
        from_port        = 443
        to_port          = 443
        protocol         = "tcp"
        security_groups  = [aws_security_group.alb_sg.id]
    }

    egress {
        description      = "Allow all outbound traffic"
        from_port        = 0
        to_port          = 0
        protocol         = "-1"
        cidr_blocks      = ["0.0.0.0/0"]
    }
    tags = {
        Name = "${var.project_name}-${var.environment}-app-server-sg"
    }
}

# Creating database or RDS Security Group
resource "aws_security_group" "rds_sg" {
    name        = "${var.project_name}-${var.environment}-rds-sg"
    description = "Security group for RDS"
    vpc_id      = aws_vpc.project_vpc.id

    ingress {
        description      = "Allow MySQL from App Server"
        from_port        = 3306
        to_port          = 3306
        protocol         = "tcp"
        security_groups  = [aws_security_group.app_server_sg.id]
    }   

    egress {
        description      = "Allow all outbound traffic"
        from_port        = 0
        to_port          = 0
        protocol         = "-1"
        cidr_blocks      = ["0.0.0.0/0"]    
    }
    tags = {
        Name = "${var.project_name}-${var.environment}-rds-sg"
    }
}

# Creating Bastion Host Security Group
resource "aws_security_group" "bastion_sg" {
    name        = "${var.project_name}-${var.environment}-bastion-sg"
    description = "Security group for Bastion Host"
    vpc_id      = aws_vpc.project_vpc.id

    ingress {
        description      = "Allow SSH from anywhere"
        from_port        = 22
        to_port          = 22
        protocol         = "tcp"
        cidr_blocks      = ["0.0.0.0/0"]
    }
    egress {
        description      = "Allow all outbound traffic"
        from_port        = 0
        to_port          = 0
        protocol         = "-1"
        cidr_blocks      = ["0.0.0.0/0"]
    }
    tags = {
        Name = "${var.project_name}-${var.environment}-bastion-sg"
    }
}