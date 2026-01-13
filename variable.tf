variable "aws_region" {
    description = "The AWS region to deploy resources in"
    type        = string
    default     = "ap-south-1"
}

variable "project_name" {
    description = "The name of the project"
    type        = string
    default     = "multi-tier-project"
}

variable "environment" {
    description = "The deployment environment"
    type        = string
    default     = "dev"
}

variable "vpc_name" {
    description = "The name of the VPC"
    type        = string
    default     = "multi-tier-project-vpc"
}

variable "ami_id" {
    description = "The AMI ID to use for EC2 instances"
    type        = string
    default     = "ami-0ced6a024bb18ff2e" 
}

variable "instance_type" {
    description = "The type of EC2 instance to use"
    type        = string
    default     = "t3.micro"
}

variable "key_pair_name" {
    description = "The name of the existing key pair to use for EC2 instances"
    type        = string
    default     = "mumbaihumair"
}

variable "db_username" {
    description = "The username for the database"
    type        = string
    default     = "humair"
}

variable "db_name" {
    description = "The name of the database"
    type        = string
    default     = "grocerydb"
}

variable "db_password" {
    description = "The password for the database"
    type        = string
    sensitive   = true
}