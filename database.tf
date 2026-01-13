# Creating DB Subnet Group
resource "aws_db_subnet_group" "db_subnet" {
    name       = "${var.project_name}-${var.environment}-db-subnet-group"
    subnet_ids = [aws_subnet.private_subnet_1.id, aws_subnet.private_subnet_2.id]

    tags = {
        Name = "${var.project_name}-${var.environment}-db-subnet-group"
    }
}

# Creating RDS Instance
resource "aws_db_instance" "app_db" {
    identifier         = "${var.project_name}-${var.environment}-db"
    allocated_storage  = 20
    engine             = "mysql"
    engine_version     = "8.0"
    instance_class     = "db.t3.micro"
    db_name            = var.db_name
    username           = var.db_username
    password           = var.db_password
    parameter_group_name = "default.mysql8.0"
    skip_final_snapshot = true
    vpc_security_group_ids = [aws_security_group.rds_sg.id]
    db_subnet_group_name   = aws_db_subnet_group.db_subnet.name

    tags = {
        Name = "${var.project_name}-${var.environment}-db"
    }
}