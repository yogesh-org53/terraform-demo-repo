data "aws_region" "current" {}
data "aws_availability_zones" "available" {}
resource "aws_vpc" "this" {
    cidr_block= var.cidr
    tags = {
        Name = "${var.project}-vpc"
    }
}
resource "aws_internet_gateway" "igw" {
    vpc_id = aws_vpc.this.id
    tags = {
        Name = "${var.project}-igw"
    }
}
resource "aws_subnet" "public" {
    for_each = var.public_sub
    vpc_id = aws_vpc.this.id
    cidr_block = each.value
    availability_zone = "${data.aws_region.current.region}${each.key}"
    tags = {
        Name = "${var.project}-public-subnet-${data.aws_region.current.region}-${each.key}"
    }
}

resource "aws_route_table" "public_rt" {
    vpc_id = aws_vpc.this.id
    route {
        cidr_block = "0.0.0.0/0"
        gateway_id = aws_internet_gateway.igw.id
    }
    tags = {
        Name = "${var.project}-public-rt"
    }

}
resource "aws_route_table_association" "public_rta" {
    for_each = aws_subnet.public
    subnet_id = each.value.id
    route_table_id = aws_route_table.public_rt.id
}
resource "aws_subnet" "private" {
    for_each = var.private_sub
    vpc_id = aws_vpc.this.id
    cidr_block = each.value
    availability_zone = "${data.aws_region.current.region}${each.key}"
    tags = {
        Name = "${var.project}-private-subnet-${data.aws_region.current.region}-${each.key}"
    }
}

resource "aws_eip" "nat" {
    domain = "vpc"
    tags = {
        Name = "nat-gateway-eip"
    }
}
resource "aws_nat_gateway" "ngw" {
    allocation_id = aws_eip.nat.id
    subnet_id = aws_subnet.public["a"].id
    tags = {
        Name = "${var.project}-ngw"
    }
    depends_on = [aws_internet_gateway.igw]
}
resource "aws_route_table" "private_rt" {
    vpc_id = aws_vpc.this.id
    route {
        cidr_block = "0.0.0.0/0"
        gateway_id = aws_nat_gateway.ngw.id
    }
    tags = {
        Name = "${var.project}-private-rt"
    }
}
resource "aws_route_table_association" "private_rta" {
    for_each = aws_subnet.private
    subnet_id = each.value.id
    route_table_id = aws_route_table.private_rt.id
}
