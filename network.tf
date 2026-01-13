# Creating a VPC 
resource "aws_vpc" "project_vpc" {
  cidr_block = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true

    tags = {
        Name = var.vpc_name
    }
}

# Creating a Public Subnet
resource "aws_subnet" "public_subnet_1" {
  vpc_id            = aws_vpc.project_vpc.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "${var.aws_region}a"

    tags = {
        Name = "${var.project_name}-${var.environment}-public-subnet-1"
    }
}
resource "aws_subnet" "public_subnet_2" {
  vpc_id            = aws_vpc.project_vpc.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "${var.aws_region}b"

    tags = {
        Name = "${var.project_name}-${var.environment}-public-subnet-2"
    }
}   

# Creating a Private Subnet
resource "aws_subnet" "private_subnet_1" {
    vpc_id          = aws_vpc.project_vpc.id
    cidr_block      = "10.0.3.0/24"
    availability_zone = "${var.aws_region}a"

    tags = {
        Name = "${var.project_name}-${var.environment}-private-subnet-1"
    }
}

resource "aws_subnet" "private_subnet_2" {
    vpc_id          = aws_vpc.project_vpc.id
    cidr_block      = "10.0.4.0/24"
    availability_zone = "${var.aws_region}b"

    tags = {
        Name = "${var.project_name}-${var.environment}-private-subnet-2"
    }
}

# Creating an Internet Gateway
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.project_vpc.id

    tags = {
        Name = "${var.project_name}-${var.environment}-igw"
    }
}

# Creating a Public Route Table
resource "aws_route_table" "public_rt" {
    vpc_id = aws_vpc.project_vpc.id

    route {
		cidr_block = "0.0.0.0/0"
		gateway_id = aws_internet_gateway.igw.id
	}
    tags = {
        Name = "${var.project_name}-${var.environment}-public-rt"
    }
}

# Creating a Route Table Association for Public Subnet
resource "aws_route_table_association" "public_rt_assoc" {
    subnet_id      = aws_subnet.public_subnet_1.id
    route_table_id = aws_route_table.public_rt.id
}
resource "aws_route_table_association" "public_rt_assoc_2" {
    subnet_id      = aws_subnet.public_subnet_2.id
    route_table_id = aws_route_table.public_rt.id
  
}

# Creating a NAT Gateway in the Public Subnet
resource "aws_eip" "nat_eip" {
    domain = "vpc"

    tags = {
        Name = "${var.project_name}-${var.environment}-nat-eip"
    }
}
resource "aws_nat_gateway" "nat_gw" {
    allocation_id = aws_eip.nat_eip.id
    subnet_id     = aws_subnet.public_subnet_1.id

    tags = {
        Name = "${var.project_name}-${var.environment}-nat-gw"
    }
}

# Creating a Private Route Table
resource "aws_route_table" "private_rt" {
    vpc_id = aws_vpc.project_vpc.id

    route {
        cidr_block = "0.0.0.0/0"
        nat_gateway_id = aws_nat_gateway.nat_gw.id
    }

    tags = {
        Name = "${var.project_name}-${var.environment}-private-rt"
    }
}

# Creating a Route Table Association for Private Subnet 1
resource "aws_route_table_association" "private_rt_assoc_1" {
    subnet_id      = aws_subnet.private_subnet_1.id
    route_table_id = aws_route_table.private_rt.id
}
# Creating a Route Table Association for Private Subnet 2
resource "aws_route_table_association" "private_rt_assoc_2" {
    subnet_id      = aws_subnet.private_subnet_2.id
    route_table_id = aws_route_table.private_rt.id
}


