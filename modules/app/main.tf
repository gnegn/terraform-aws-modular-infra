data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
}
# Gets the latest Ubuntu AMI so the config stays up to date and works in any AWS region


resource "aws_launch_template" "this" {
  name_prefix   = "app-server-lt-"
  image_id      = data.aws_ami.ubuntu.id
  instance_type = "t3.micro"
  key_name      = var.key_name

  iam_instance_profile {
    name = var.instance_profile_name
  }

  network_interfaces {
    associate_public_ip_address = false
    security_groups             = [var.security_group_id]
  }

  user_data = base64encode(templatefile("${path.root}/scripts/userdata.sh", {
    bucket_name = var.bucket_name
  }))

  tag_specifications {
    resource_type = "instance"
    tags          = { Name = "App-Server-ASG" }
  }

  lifecycle {
    create_before_destroy = true
  }
}
# App Instances Template Module (Golden AMI) 

resource "aws_autoscaling_group" "this" {
  name                      = "app-asg"
  health_check_type         = "ELB"
  vpc_zone_identifier       = var.private_subnet_ids
  max_size                  = 4
  min_size                  = 2
  desired_capacity          = 2
  health_check_grace_period = 300

  launch_template {
    id      = aws_launch_template.this.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "App-Instance-ASG"
    propagate_at_launch = true
  }
}
