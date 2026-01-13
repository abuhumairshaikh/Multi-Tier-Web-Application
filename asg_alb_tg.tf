# Creating Target Group for Application Load Balancer
resource "aws_lb_target_group" "app_tg" {
    name     = "${var.project_name}-${var.environment}-app-tg"
    port     = 80
    protocol = "HTTP"
    vpc_id   = aws_vpc.project_vpc.id

    health_check {
        path                = "/"
        protocol            = "HTTP"
        matcher             = "200-399"
        interval            = 5
        timeout             = 4
        healthy_threshold   = 2
        unhealthy_threshold = 2
    }

    tags = {
        Name = "${var.project_name}-${var.environment}-app-tg"
    }
}

# Creating Application Load Balancer
resource "aws_lb" "app_load_balancer" {
    name               = "${var.project_name}-${var.environment}-alb"
    internal           = false
    load_balancer_type = "application"
    security_groups    = [aws_security_group.alb_sg.id]
    subnets            = [aws_subnet.public_subnet_1.id, aws_subnet.public_subnet_2.id]


    tags = {
        Name = "${var.project_name}-${var.environment}-alb"
    }
}

# Creating Listener for Application Load Balancer
resource "aws_lb_listener" "app_alb_listener" {
    load_balancer_arn = aws_lb.app_load_balancer.arn
    port              = "80"
    protocol          = "HTTP"

    default_action {
        type             = "forward"
        target_group_arn = aws_lb_target_group.app_tg.arn
    }
}

# Add instances to Target Group
resource "aws_lb_target_group_attachment" "app_tg_attachment" {
    target_group_arn = aws_lb_target_group.app_tg.arn
    target_id        = aws_instance.app_server.id
    port             = 80
}








# # Creating Launch Configuration for Auto Scaling Group
# resource "aws_launch_configuration" "app_launch_config" {
#     name          = "${var.project_name}-${var.environment}-app-launch-config"
#     image_id      = var.ami_id
#     instance_type = "t3.micro"
#     security_groups = [aws_security_group.app_server_sg.id]
#     user_data     = <<-EOF
#                     #!/bin/bash
#                     sudo yum update -y
#                     sudo yum install httpd git mariadb105 php-fpm php-mysqli -y
#                     sudo systemctl start httpd
#                     sudo systemctl enable httpd
#                     cd /home/ec2-user/
#                     sudo git clone https://github.com/marukunal61/my-task-06.git
#                     cd my-task-06
#                     sudo mysql -h ${aws_db_instance.app_db.address} -u ${var.db_username} -p${var.db_password} ${var.db_name} < init.sql
#                     sudo cp -r * /var/www/html/
#                     sudo systemctl restart httpd
#                     EOF

#     lifecycle {
#         create_before_destroy = true
#     }
# }

# # Creating Auto Scaling Group for Application Servers
# resource "aws_autoscaling_group" "app_asg" {
#     desired_capacity     = 2
#     max_size             = 3
#     min_size             = 2
#     vpc_zone_identifier  = [aws_subnet.private_subnet_1.id, aws_subnet.private_subnet_2.id]
#     launch_configuration = aws_launch_configuration.app_launch_config.name
#     target_group_arns    = [aws_lb_target_group.app_tg.arn]

#     tag {
#         key                 = "Name"
#         value               = "${var.project_name}-${var.environment}-app-server"
#         propagate_at_launch = true
#     }

#     lifecycle {
#         create_before_destroy = true
#     }
# }