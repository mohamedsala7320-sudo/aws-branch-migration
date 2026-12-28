data "aws_ssm_parameter" "ami" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

resource "aws_eip" "hub" {
  domain = "vpc"
  tags   = { Name = "niletech-vpn-eip" }
}

resource "aws_security_group" "hub" {
  name   = "niletech-vpn-hub-sg"
  vpc_id = var.vpc_id
}

resource "aws_security_group" "branch" {
  name   = "niletech-branch-sg"
  vpc_id = aws_vpc.branch.id
}

resource "aws_vpc_security_group_egress_rule" "hub" {
  security_group_id = aws_security_group.hub.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_vpc_security_group_egress_rule" "branch" {
  security_group_id = aws_security_group.branch.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_vpc_security_group_ingress_rule" "wireguard" {
  security_group_id = aws_security_group.hub.id
  cidr_ipv4         = "${aws_instance.branch.public_ip}/32"
  from_port         = 51820
  to_port           = 51820
  ip_protocol       = "udp"
}

resource "aws_instance" "hub" {
  ami                         = data.aws_ssm_parameter.ami.value
  instance_type               = "t3.micro"
  subnet_id                   = var.hub_subnet_id
  associate_public_ip_address = true
  source_dest_check           = false
  vpc_security_group_ids      = [aws_security_group.hub.id]
  iam_instance_profile        = aws_iam_instance_profile.vpn["hub"].name
  user_data_replace_on_change = true

  user_data = templatefile("${path.module}/user_data.sh.tftpl", {
    region      = var.region
    side        = "hub"
    peer        = "branch"
    address     = "10.200.0.1/32"
    allowed_ips = "${var.branch_cidr}, 10.200.0.2/32"
    cloud_cidr  = var.cloud_cidr
    local_ip    = ""
    endpoint    = ""
  })

  metadata_options {
    http_tokens = "required"
  }

  tags = { Name = "niletech-vpn-hub" }
}

resource "aws_eip_association" "hub" {
  instance_id   = aws_instance.hub.id
  allocation_id = aws_eip.hub.id
}

resource "aws_instance" "branch" {
  ami                         = data.aws_ssm_parameter.ami.value
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.branch.id
  private_ip                  = var.branch_ip
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.branch.id]
  iam_instance_profile        = aws_iam_instance_profile.vpn["branch"].name
  user_data_replace_on_change = true

  user_data = templatefile("${path.module}/user_data.sh.tftpl", {
    region      = var.region
    side        = "branch"
    peer        = "hub"
    address     = "10.200.0.2/32"
    allowed_ips = "${var.cloud_cidr}, 10.200.0.1/32"
    cloud_cidr  = var.cloud_cidr
    local_ip    = var.branch_ip
    endpoint    = aws_eip.hub.public_ip
  })

  metadata_options {
    http_tokens = "required"
  }

  tags       = { Name = "niletech-branch-gw" }
  depends_on = [aws_route.branch_internet, aws_route_table_association.branch]
}

resource "aws_route" "to_branch" {
  route_table_id         = var.app_route_table_id
  destination_cidr_block = var.branch_cidr
  network_interface_id   = aws_instance.hub.primary_network_interface_id
}
