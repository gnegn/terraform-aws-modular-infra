# AWS Multi-VPC Scalable Infrastructure

This repository contains a production-grade Terraform configuration implementing a highly available, multi-VPC network architecture on AWS. The project demonstrates advanced Infrastructure as Code (IaC) principles, including modularization, automated peering via Transit Gateway, and secure traffic routing.

## Architectural Overview

The project deploys a segmented network topology designed for high availability and security:

* **Management VPC**: Hosts the Bastion host (Jump box) for secure administrative access.
* **Application VPC**: A multi-tiered environment hosting the application workload within private subnets.
* **Transit Gateway (TGW)**: Acts as a central hub, managing routing between VPCs, replacing traditional complex VPC Peering meshes.
* **External Load Balancing**: An Application Load Balancer (ALB) manages ingress traffic and performs health checks.
* **Elasticity**: Auto Scaling Groups (ASG) ensure the application tier scales horizontally based on demand across multiple Availability Zones.
* **Observability**: Integrated VPC Flow Logs for deep traffic analysis and security auditing.
* **IaC Best Practices**: 100% modular code with strict variable typing.

```mermaid
graph LR
    %% Cloud Layer
    TGW((Transit Gateway))
    Bastion[Bastion Host / EC2]
    ALB[Application Load Balancer]
    ASG[Auto Scaling Group]
    APP_1[App Instance]
    APP_2[App Instance]
    NAT[NAT Gateway]
    IGW[Internet Gateway]
    S3_State[S3 Bucket - Terraform / index.html]
    User((DevOps / User))
    TerraformCLI(Terraform CLI)

    User -->|SSH / my_ip| Bastion
    User -->|HTTP/80| ALB
    ALB --> ASG
    ASG --> APP_1
    ASG --> APP_2
    APP_1 --> NAT
    APP_2 --> NAT
    NAT --> IGW
    IGW --> Internet((Internet))
    Bastion <--> TGW
    TGW <--> ASG
    TerraformCLI -->|Deploy index.html| S3_State
    S3_State -->|Provision Launch Template| ALB

    style TGW fill:#888,stroke:#333,color:#111
    style Bastion fill:#888,stroke:#333,color:#111
    style ALB fill:#888,stroke:#333,color:#111
    style ASG fill:#888,stroke:#333,color:#111
    style APP_1 fill:#888,stroke:#333,color:#111
    style APP_2 fill:#888,stroke:#333,color:#111
    style NAT fill:#888,stroke:#333,color:#111
    style IGW fill:#888,stroke:#333,color:#111
    style S3_State fill:#444,stroke:#333,color:#fff
    style User fill:#888,stroke:#333,color:#111
    style TerraformCLI fill:#444,stroke:#333,color:#fff
```

## Key Implementations

### 1. Advanced Decoupling & Modularization

The infrastructure is broken down into reusable modules (`vpc`, `bastion`, `app`, `alb`). This allows for independent scaling of infrastructure components and better team collaboration.

### 2. Automated Dependency Management

Instead of hardcoding resource IDs, this project utilizes **Terraform Outputs and Variables** to create implicit dependencies. For example, the Application tier automatically retrieves the SSH Key Name and Security Group IDs from the Bastion and Network modules.

### 3. Security-First Approach

* **Private Isolation**: Application instances are strictly located in private subnets with no direct internet access.
* **Managed Access**: Entry is only possible via a hardened Bastion host using SSH keys generated on-the-fly via the `tls` provider.
* **Flow Logging**: VPC Flow Logs are enabled and integrated with CloudWatch for audit trails and network troubleshooting.

### 4. High Availability (HA)

The architecture spans across multiple Availability Zones (AZs). The ALB and ASG are configured to handle AZ failure gracefully without manual intervention.

---

## Infrastructure Documentation

### Resource Matrix

| Component | Description | Connectivity |
| --- | --- | --- |
| **Transit Gateway** | Centralized Routing Hub | Cross-VPC (172.32.0.0/16 <-> 192.168.0.0/16) |
| **ALB** | Public-facing Application Load Balancer | Internet -> Port 80 -> Target Group |
| **ASG** | Auto Scaling Group (min: 2, max: 4) | Internal-only |
| **NAT Gateway** | Managed Outbound Access | Private Subnets -> Internet |

### Prerequisites

* Terraform Installed
* An active **AWS Account**.
* *Note: It is highly recommended to use **AWS IAM Identity Center (SSO)** for secure, short-lived credential management.*


* AWS CLI configured with your SSO profile.

---

## Deployment Guide

### 1. Configuration (`terraform.tfvars`)

To run this project, you must provide your specific environment variables. Create a file named `terraform.tfvars` in the root directory and populate it with your data:

```hcl
region  = "eu-north-1"
profile = "your_aws_sso_profile" # The profile name from your ~/.aws/config
my_ip   = "12.34.56.78"         # Your public IP for SSH access to Bastion

```

### 2. Initialization

Fetch providers and initialize the backend:

```bash
terraform init

```

### 3. Validation & Planning

Ensure the configuration is syntactically correct and inspect the execution plan:

```bash
terraform validate
terraform plan -out=tfplan

```

### 4. Execution

Apply the changes to your AWS environment:

```bash
terraform apply "tfplan"

```

<details>
<summary><b>View Execution Plan Example</b></summary>

```hcl

Terraform used the selected providers to generate the following execution
plan. Resource actions are indicated with the following symbols:
  32m+ create

Terraform will perform the following actions:

  # aws_ec2_transit_gateway.tgw will be created
   resource "aws_ec2_transit_gateway" "tgw" {
       amazon_side_asn                    = 64512
       arn                                = (known after apply)
       association_default_route_table_id = (known after apply)
       auto_accept_shared_attachments     = "disable"
       default_route_table_association    = "enable"
       default_route_table_propagation    = "enable"
       description                        = "main-tgw"
       dns_support                        = "enable"
       encryption_support                 = (known after apply)
       id                                 = (known after apply)
       multicast_support                  = "disable"
       owner_id                           = (known after apply)
       propagation_default_route_table_id = (known after apply)
       region                             = "eu-north-1"
       security_group_referencing_support = "disable"
       tags                               = {
           "Name" = "main-tgw"
        }
       tags_all                           = {
           "Name"    = "main-tgw"
           "Project" = "Terraform AWS Multi VPC Architecture"
        }
       vpn_ecmp_support                   = "enable"
    }

  # aws_ec2_transit_gateway_vpc_attachment.app_attach will be created
   resource "aws_ec2_transit_gateway_vpc_attachment" "app_attach" {
       appliance_mode_support                          = "disable"
       arn                                             = (known after apply)
       dns_support                                     = "enable"
       id                                              = (known after apply)
       ipv6_support                                    = "disable"
       region                                          = "eu-north-1"
       security_group_referencing_support              = (known after apply)
       subnet_ids                                      = (known after apply)
       tags_all                                        = {
           "Project" = "Terraform AWS Multi VPC Architecture"
        }
       transit_gateway_default_route_table_association = (known after apply)
       transit_gateway_default_route_table_propagation = (known after apply)
       transit_gateway_id                              = (known after apply)
       vpc_id                                          = (known after apply)
       vpc_owner_id                                    = (known after apply)
    }

  # aws_ec2_transit_gateway_vpc_attachment.mgmt_attach will be created
   resource "aws_ec2_transit_gateway_vpc_attachment" "mgmt_attach" {
       appliance_mode_support                          = "disable"
       arn                                             = (known after apply)
       dns_support                                     = "enable"
       id                                              = (known after apply)
       ipv6_support                                    = "disable"
       region                                          = "eu-north-1"
       security_group_referencing_support              = (known after apply)
       subnet_ids                                      = (known after apply)
       tags_all                                        = {
           "Project" = "Terraform AWS Multi VPC Architecture"
        }
       transit_gateway_default_route_table_association = (known after apply)
       transit_gateway_default_route_table_propagation = (known after apply)
       transit_gateway_id                              = (known after apply)
       vpc_id                                          = (known after apply)
       vpc_owner_id                                    = (known after apply)
    }

  # aws_route.app_to_mgmt will be created
   resource "aws_route" "app_to_mgmt" {
       destination_cidr_block = "192.168.0.0/16"
       id                     = (known after apply)
       instance_id            = (known after apply)
       instance_owner_id      = (known after apply)
       network_interface_id   = (known after apply)
       origin                 = (known after apply)
       region                 = "eu-north-1"
       route_table_id         = (known after apply)
       state                  = (known after apply)
       transit_gateway_id     = (known after apply)
    }

  # aws_route.mgmt_to_app will be created
   resource "aws_route" "mgmt_to_app" {
       destination_cidr_block = "172.32.0.0/16"
       id                     = (known after apply)
       instance_id            = (known after apply)
       instance_owner_id      = (known after apply)
       network_interface_id   = (known after apply)
       origin                 = (known after apply)
       region                 = "eu-north-1"
       route_table_id         = (known after apply)
       state                  = (known after apply)
       transit_gateway_id     = (known after apply)
    }

  # module.alb.aws_autoscaling_attachment.ags-attach will be created
   resource "aws_autoscaling_attachment" "ags-attach" {
       autoscaling_group_name = "app-asg"
       id                     = (known after apply)
       lb_target_group_arn    = (known after apply)
       region                 = "eu-north-1"
    }

  # module.alb.aws_lb.this will be created
   resource "aws_lb" "this" {
       arn                                                          = (known after apply)
       arn_suffix                                                   = (known after apply)
       client_keep_alive                                            = 3600
       desync_mitigation_mode                                       = "defensive"
       dns_name                                                     = (known after apply)
       drop_invalid_header_fields                                   = false
       enable_deletion_protection                                   = false
       enable_http2                                                 = true
       enable_tls_version_and_cipher_suite_headers                  = false
       enable_waf_fail_open                                         = false
       enable_xff_client_port                                       = false
       enable_zonal_shift                                           = false
       enforce_security_group_inbound_rules_on_private_link_traffic = (known after apply)
       id                                                           = (known after apply)
       idle_timeout                                                 = 60
       internal                                                     = (known after apply)
       ip_address_type                                              = (known after apply)
       load_balancer_type                                           = "application"
       name                                                         = "alb-main"
       name_prefix                                                  = (known after apply)
       preserve_host_header                                         = false
       region                                                       = "eu-north-1"
       secondary_ips_auto_assigned_per_subnet                       = (known after apply)
       security_groups                                              = (known after apply)
       subnets                                                      = (known after apply)
       tags                                                         = {
           "Name" = "ALB"
        }
       tags_all                                                     = {
           "Name"    = "ALB"
           "Project" = "Terraform AWS Multi VPC Architecture"
        }
       vpc_id                                                       = (known after apply)
       xff_header_processing_mode                                   = "append"
       zone_id                                                      = (known after apply)

       subnet_mapping (known after apply)
    }

  # module.alb.aws_lb_listener.http will be created
   resource "aws_lb_listener" "http" {
       arn                                                                   = (known after apply)
       id                                                                    = (known after apply)
       load_balancer_arn                                                     = (known after apply)
       port                                                                  = 80
       protocol                                                              = "HTTP"
       region                                                                = "eu-north-1"
       routing_http_request_x_amzn_mtls_clientcert_header_name               = (known after apply)
       routing_http_request_x_amzn_mtls_clientcert_issuer_header_name        = (known after apply)
       routing_http_request_x_amzn_mtls_clientcert_leaf_header_name          = (known after apply)
       routing_http_request_x_amzn_mtls_clientcert_serial_number_header_name = (known after apply)
       routing_http_request_x_amzn_mtls_clientcert_subject_header_name       = (known after apply)
       routing_http_request_x_amzn_mtls_clientcert_validity_header_name      = (known after apply)
       routing_http_request_x_amzn_tls_cipher_suite_header_name              = (known after apply)
       routing_http_request_x_amzn_tls_version_header_name                   = (known after apply)
       routing_http_response_access_control_allow_credentials_header_value   = (known after apply)
       routing_http_response_access_control_allow_headers_header_value       = (known after apply)
       routing_http_response_access_control_allow_methods_header_value       = (known after apply)
       routing_http_response_access_control_allow_origin_header_value        = (known after apply)
       routing_http_response_access_control_expose_headers_header_value      = (known after apply)
       routing_http_response_access_control_max_age_header_value             = (known after apply)
       routing_http_response_content_security_policy_header_value            = (known after apply)
       routing_http_response_server_enabled                                  = (known after apply)
       routing_http_response_strict_transport_security_header_value          = (known after apply)
       routing_http_response_x_content_type_options_header_value             = (known after apply)
       routing_http_response_x_frame_options_header_value                    = (known after apply)
       ssl_policy                                                            = (known after apply)
       tags_all                                                              = {
           "Project" = "Terraform AWS Multi VPC Architecture"
        }
       tcp_idle_timeout_seconds                                              = (known after apply)

       default_action {
           order            = (known after apply)
           target_group_arn = (known after apply)
           type             = "forward"
        }

       mutual_authentication (known after apply)
    }

  # module.alb.aws_lb_target_group.lb-target-group will be created
   resource "aws_lb_target_group" "lb-target-group" {
       arn                                = (known after apply)
       arn_suffix                         = (known after apply)
       connection_termination             = (known after apply)
       deregistration_delay               = "300"
       id                                 = (known after apply)
       ip_address_type                    = (known after apply)
       lambda_multi_value_headers_enabled = false
       load_balancer_arns                 = (known after apply)
       load_balancing_algorithm_type      = (known after apply)
       load_balancing_anomaly_mitigation  = (known after apply)
       load_balancing_cross_zone_enabled  = (known after apply)
       name                               = "alb-target-group"
       name_prefix                        = (known after apply)
       port                               = 80
       preserve_client_ip                 = (known after apply)
       protocol                           = "HTTP"
       protocol_version                   = (known after apply)
       proxy_protocol_v2                  = false
       region                             = "eu-north-1"
       slow_start                         = 0
       tags                               = {
           "Name" = "Target-Group"
        }
       tags_all                           = {
           "Name"    = "Target-Group"
           "Project" = "Terraform AWS Multi VPC Architecture"
        }
       target_type                        = "instance"
       vpc_id                             = (known after apply)

       health_check {
           enabled             = true
           healthy_threshold   = 3
           interval            = 30
           matcher             = "200"
           path                = "/"
           port                = "traffic-port"
           protocol            = "HTTP"
           timeout             = 5
           unhealthy_threshold = 2
        }

       stickiness (known after apply)

       target_failover (known after apply)

       target_group_health (known after apply)

       target_health_state (known after apply)
    }

  # module.app.aws_autoscaling_group.this will be created
   resource "aws_autoscaling_group" "this" {
       arn                              = (known after apply)
       availability_zones               = (known after apply)
       default_cooldown                 = (known after apply)
       desired_capacity                 = 2
       force_delete                     = false
       force_delete_warm_pool           = false
       health_check_grace_period        = 300
       health_check_type                = "ELB"
       id                               = (known after apply)
       ignore_failed_scaling_activities = false
       load_balancers                   = (known after apply)
       max_size                         = 4
       metrics_granularity              = "inute"
       min_size                         = 2
       name                             = "app-asg"
       name_prefix                      = (known after apply)
       predicted_capacity               = (known after apply)
       protect_from_scale_in            = false
       region                           = "eu-north-1"
       service_linked_role_arn          = (known after apply)
       target_group_arns                = (known after apply)
       vpc_zone_identifier              = (known after apply)
       wait_for_capacity_timeout        = "1"
       warm_pool_size                   = (known after apply)

       availability_zone_distribution (known after apply)

       capacity_reservation_specification (known after apply)

       launch_template {
           id      = (known after apply)
           name    = (known after apply)
           version = "$Latest"
        }

       mixed_instances_policy (known after apply)

       tag {
           key                 = "Name"
           propagate_at_launch = true
           value               = "App-Instance-ASG"
        }

       traffic_source (known after apply)
    }

  # module.app.aws_launch_template.this will be created
   resource "aws_launch_template" "this" {
       arn             = (known after apply)
       default_version = (known after apply)
       id              = (known after apply)
       image_id        = "ami-02e70da87e10e9324"
       instance_type   = "t3.micro"
       key_name        = "bastion-key"
       latest_version  = (known after apply)
       name            = (known after apply)
       name_prefix     = "app-server-lt-"
       region          = "eu-north-1"
       tags_all        = {
           "Project" = "Terraform AWS Multi VPC Architecture"
        }
       user_data       = (known after apply)

       iam_instance_profile {
           name = "app-server-instance-profile"
        }

       metadata_options (known after apply)

       network_interfaces {
           associate_public_ip_address = "false"
           security_groups             = (known after apply)
        }

       tag_specifications {
           resource_type = "instance"
           tags          = {
               "Name" = "App-Server-ASG"
            }
        }
    }

  # module.app_vpc.aws_cloudwatch_log_group.vpc_log_group will be created
   resource "aws_cloudwatch_log_group" "vpc_log_group" {
       arn                         = (known after apply)
       deletion_protection_enabled = (known after apply)
       id                          = (known after apply)
       log_group_class             = (known after apply)
       name                        = "/aws/vpc-flow-logs/App-VPC"
       name_prefix                 = (known after apply)
       region                      = "eu-north-1"
       retention_in_days           = 3
       skip_destroy                = false
       tags_all                    = {
           "Project" = "Terraform AWS Multi VPC Architecture"
        }
    }

  # module.app_vpc.aws_eip.eip[0] will be created
   resource "aws_eip" "eip" {
       allocation_id        = (known after apply)
       arn                  = (known after apply)
       association_id       = (known after apply)
       carrier_ip           = (known after apply)
       customer_owned_ip    = (known after apply)
       domain               = "vpc"
       id                   = (known after apply)
       instance             = (known after apply)
       ipam_pool_id         = (known after apply)
       network_border_group = (known after apply)
       network_interface    = (known after apply)
       private_dns          = (known after apply)
       private_ip           = (known after apply)
       ptr_record           = (known after apply)
       public_dns           = (known after apply)
       public_ip            = (known after apply)
       public_ipv4_pool     = (known after apply)
       region               = "eu-north-1"
       tags_all             = {
           "Project" = "Terraform AWS Multi VPC Architecture"
        }
    }

  # module.app_vpc.aws_flow_log.main will be created
   resource "aws_flow_log" "main" {
       arn                      = (known after apply)
       iam_role_arn             = (known after apply)
       id                       = (known after apply)
       log_destination          = (known after apply)
       log_destination_type     = "cloud-watch-logs"
       log_format               = (known after apply)
       max_aggregation_interval = 600
       region                   = "eu-north-1"
       tags_all                 = {
           "Project" = "Terraform AWS Multi VPC Architecture"
        }
       traffic_type             = "ALL"
       vpc_id                   = (known after apply)
    }

  # module.app_vpc.aws_iam_role.vpc_flow_log_role will be created
   resource "aws_iam_role" "vpc_flow_log_role" {
       arn                   = (known after apply)
       assume_role_policy    = jsonencode(
            {
               Statement = [
                   {
                       Action    = "sts:AssumeRole"
                       Effect    = "Allow"
                       Principal = {
                           Service = "vpc-flow-logs.amazonaws.com"
                        }
                    },
                ]
               Version   = "2012-10-17"
            }
        )
       create_date           = (known after apply)
       force_detach_policies = false
       id                    = (known after apply)
       managed_policy_arns   = (known after apply)
       max_session_duration  = 3600
       name                  = "App-VPC-flow-log-role"
       name_prefix           = (known after apply)
       path                  = "/"
       tags_all              = {
           "Project" = "Terraform AWS Multi VPC Architecture"
        }
       unique_id             = (known after apply)

       inline_policy (known after apply)
    }

  # module.app_vpc.aws_iam_role_policy.vpc_flow_log_policy will be created
   resource "aws_iam_role_policy" "vpc_flow_log_policy" {
       id          = (known after apply)
       name        = "App-VPC-flow-log-policy"
       name_prefix = (known after apply)
       policy      = jsonencode(
            {
               Statement = [
                   {
                       Action   = [
                           "logs:CreateLogStream",
                           "logs:PutLogEvents",
                           "logs:DescribeLogGroups",
                           "logs:DescribeLogStreams",
                        ]
                       Effect   = "Allow"
                       Resource = "*"
                    },
                ]
               Version   = "2012-10-17"
            }
        )
       role        = (known after apply)
    }

  # module.app_vpc.aws_internet_gateway.igw will be created
   resource "aws_internet_gateway" "igw" {
       arn      = (known after apply)
       id       = (known after apply)
       owner_id = (known after apply)
       region   = "eu-north-1"
       tags     = {
           "Name" = "App-VPC-igw"
        }
       tags_all = {
           "Name"    = "App-VPC-igw"
           "Project" = "Terraform AWS Multi VPC Architecture"
        }
       vpc_id   = (known after apply)
    }

  # module.app_vpc.aws_nat_gateway.ngw[0] will be created
   resource "aws_nat_gateway" "ngw" {
       allocation_id                      = (known after apply)
       association_id                     = (known after apply)
       auto_provision_zones               = (known after apply)
       auto_scaling_ips                   = (known after apply)
       availability_mode                  = (known after apply)
       connectivity_type                  = "public"
       id                                 = (known after apply)
       network_interface_id               = (known after apply)
       private_ip                         = (known after apply)
       public_ip                          = (known after apply)
       region                             = "eu-north-1"
       regional_nat_gateway_address       = (known after apply)
       regional_nat_gateway_auto_mode     = (known after apply)
       route_table_id                     = (known after apply)
       secondary_allocation_ids           = (known after apply)
       secondary_private_ip_address_count = (known after apply)
       secondary_private_ip_addresses     = (known after apply)
       subnet_id                          = (known after apply)
       tags                               = {
           "Name" = "App-VPC-ngw"
        }
       tags_all                           = {
           "Name"    = "App-VPC-ngw"
           "Project" = "Terraform AWS Multi VPC Architecture"
        }
       vpc_id                             = (known after apply)
    }

  # module.app_vpc.aws_route_table.rt_private[0] will be created
   resource "aws_route_table" "rt_private" {
       arn              = (known after apply)
       id               = (known after apply)
       owner_id         = (known after apply)
       propagating_vgws = (known after apply)
       region           = "eu-north-1"
       route            = [
           {
               cidr_block                 = "0.0.0.0/0"
               nat_gateway_id             = (known after apply)
                9# (11 unchanged attributes hidden)
            },
        ]
       tags_all         = {
           "Project" = "Terraform AWS Multi VPC Architecture"
        }
       vpc_id           = (known after apply)
    }

  # module.app_vpc.aws_route_table.rt_public will be created
   resource "aws_route_table" "rt_public" {
       arn              = (known after apply)
       id               = (known after apply)
       owner_id         = (known after apply)
       propagating_vgws = (known after apply)
       region           = "eu-north-1"
       route            = [
           {
               cidr_block                 = "0.0.0.0/0"
               gateway_id                 = (known after apply)
                9# (11 unchanged attributes hidden)
            },
        ]
       tags_all         = {
           "Project" = "Terraform AWS Multi VPC Architecture"
        }
       vpc_id           = (known after apply)
    }

  # module.app_vpc.aws_route_table_association.private_assoc[0] will be created
   resource "aws_route_table_association" "private_assoc" {
       id             = (known after apply)
       region         = "eu-north-1"
       route_table_id = (known after apply)
       subnet_id      = (known after apply)
    }

  # module.app_vpc.aws_route_table_association.private_assoc[1] will be created
   resource "aws_route_table_association" "private_assoc" {
       id             = (known after apply)
       region         = "eu-north-1"
       route_table_id = (known after apply)
       subnet_id      = (known after apply)
    }

  # module.app_vpc.aws_route_table_association.public_assoc[0] will be created
   resource "aws_route_table_association" "public_assoc" {
       id             = (known after apply)
       region         = "eu-north-1"
       route_table_id = (known after apply)
       subnet_id      = (known after apply)
    }

  # module.app_vpc.aws_route_table_association.public_assoc[1] will be created
   resource "aws_route_table_association" "public_assoc" {
       id             = (known after apply)
       region         = "eu-north-1"
       route_table_id = (known after apply)
       subnet_id      = (known after apply)
    }

  # module.app_vpc.aws_subnet.private[0] will be created
   resource "aws_subnet" "private" {
       arn                                            = (known after apply)
       assign_ipv6_address_on_creation                = false
       availability_zone                              = "eu-north-1a"
       availability_zone_id                           = (known after apply)
       cidr_block                                     = "172.32.10.0/24"
       enable_dns64                                   = false
       enable_resource_name_dns_a_record_on_launch    = false
       enable_resource_name_dns_aaaa_record_on_launch = false
       id                                             = (known after apply)
       ipv6_cidr_block                                = (known after apply)
       ipv6_cidr_block_association_id                 = (known after apply)
       ipv6_native                                    = false
       map_public_ip_on_launch                        = false
       owner_id                                       = (known after apply)
       private_dns_hostname_type_on_launch            = (known after apply)
       region                                         = "eu-north-1"
       tags                                           = {
           "Name" = "App-VPC-private-0"
        }
       tags_all                                       = {
           "Name"    = "App-VPC-private-0"
           "Project" = "Terraform AWS Multi VPC Architecture"
        }
       vpc_id                                         = (known after apply)
    }

  # module.app_vpc.aws_subnet.private[1] will be created
   resource "aws_subnet" "private" {
       arn                                            = (known after apply)
       assign_ipv6_address_on_creation                = false
       availability_zone                              = "eu-north-1b"
       availability_zone_id                           = (known after apply)
       cidr_block                                     = "172.32.11.0/24"
       enable_dns64                                   = false
       enable_resource_name_dns_a_record_on_launch    = false
       enable_resource_name_dns_aaaa_record_on_launch = false
       id                                             = (known after apply)
       ipv6_cidr_block                                = (known after apply)
       ipv6_cidr_block_association_id                 = (known after apply)
       ipv6_native                                    = false
       map_public_ip_on_launch                        = false
       owner_id                                       = (known after apply)
       private_dns_hostname_type_on_launch            = (known after apply)
       region                                         = "eu-north-1"
       tags                                           = {
           "Name" = "App-VPC-private-1"
        }
       tags_all                                       = {
           "Name"    = "App-VPC-private-1"
           "Project" = "Terraform AWS Multi VPC Architecture"
        }
       vpc_id                                         = (known after apply)
    }

  # module.app_vpc.aws_subnet.public[0] will be created
   resource "aws_subnet" "public" {
       arn                                            = (known after apply)
       assign_ipv6_address_on_creation                = false
       availability_zone                              = "eu-north-1a"
       availability_zone_id                           = (known after apply)
       cidr_block                                     = "172.32.1.0/24"
       enable_dns64                                   = false
       enable_resource_name_dns_a_record_on_launch    = false
       enable_resource_name_dns_aaaa_record_on_launch = false
       id                                             = (known after apply)
       ipv6_cidr_block                                = (known after apply)
       ipv6_cidr_block_association_id                 = (known after apply)
       ipv6_native                                    = false
       map_public_ip_on_launch                        = true
       owner_id                                       = (known after apply)
       private_dns_hostname_type_on_launch            = (known after apply)
       region                                         = "eu-north-1"
       tags                                           = {
           "Name" = "App-VPC-public-0"
        }
       tags_all                                       = {
           "Name"    = "App-VPC-public-0"
           "Project" = "Terraform AWS Multi VPC Architecture"
        }
       vpc_id                                         = (known after apply)
    }

  # module.app_vpc.aws_subnet.public[1] will be created
   resource "aws_subnet" "public" {
       arn                                            = (known after apply)
       assign_ipv6_address_on_creation                = false
       availability_zone                              = "eu-north-1b"
       availability_zone_id                           = (known after apply)
       cidr_block                                     = "172.32.2.0/24"
       enable_dns64                                   = false
       enable_resource_name_dns_a_record_on_launch    = false
       enable_resource_name_dns_aaaa_record_on_launch = false
       id                                             = (known after apply)
       ipv6_cidr_block                                = (known after apply)
       ipv6_cidr_block_association_id                 = (known after apply)
       ipv6_native                                    = false
       map_public_ip_on_launch                        = true
       owner_id                                       = (known after apply)
       private_dns_hostname_type_on_launch            = (known after apply)
       region                                         = "eu-north-1"
       tags                                           = {
           "Name" = "App-VPC-public-1"
        }
       tags_all                                       = {
           "Name"    = "App-VPC-public-1"
           "Project" = "Terraform AWS Multi VPC Architecture"
        }
       vpc_id                                         = (known after apply)
    }

  # module.app_vpc.aws_vpc.main will be created
   resource "aws_vpc" "main" {
       arn                                  = (known after apply)
       cidr_block                           = "172.32.0.0/16"
       default_network_acl_id               = (known after apply)
       default_route_table_id               = (known after apply)
       default_security_group_id            = (known after apply)
       dhcp_options_id                      = (known after apply)
       enable_dns_hostnames                 = true
       enable_dns_support                   = true
       enable_network_address_usage_metrics = (known after apply)
       id                                   = (known after apply)
       instance_tenancy                     = "default"
       ipv6_association_id                  = (known after apply)
       ipv6_cidr_block                      = (known after apply)
       ipv6_cidr_block_network_border_group = (known after apply)
       main_route_table_id                  = (known after apply)
       owner_id                             = (known after apply)
       region                               = "eu-north-1"
       tags                                 = {
           "Name" = "App-VPC"
        }
       tags_all                             = {
           "Name"    = "App-VPC"
           "Project" = "Terraform AWS Multi VPC Architecture"
        }
    }

  # module.bastion.aws_eip.this will be created
   resource "aws_eip" "this" {
       allocation_id        = (known after apply)
       arn                  = (known after apply)
       association_id       = (known after apply)
       carrier_ip           = (known after apply)
       customer_owned_ip    = (known after apply)
       domain               = "vpc"
       id                   = (known after apply)
       instance             = (known after apply)
       ipam_pool_id         = (known after apply)
       network_border_group = (known after apply)
       network_interface    = (known after apply)
       private_dns          = (known after apply)
       private_ip           = (known after apply)
       ptr_record           = (known after apply)
       public_dns           = (known after apply)
       public_ip            = (known after apply)
       public_ipv4_pool     = (known after apply)
       region               = "eu-north-1"
       tags                 = {
           "Name" = "bastion-eip"
        }
       tags_all             = {
           "Name"    = "bastion-eip"
           "Project" = "Terraform AWS Multi VPC Architecture"
        }
    }

  # module.bastion.aws_instance.this will be created
   resource "aws_instance" "this" {
       ami                                  = "ami-02e70da87e10e9324"
       arn                                  = (known after apply)
       associate_public_ip_address          = true
       availability_zone                    = (known after apply)
       disable_api_stop                     = (known after apply)
       disable_api_termination              = (known after apply)
       ebs_optimized                        = (known after apply)
       enable_primary_ipv6                  = (known after apply)
       force_destroy                        = false
       get_password_data                    = false
       host_id                              = (known after apply)
       host_resource_group_arn              = (known after apply)
       iam_instance_profile                 = (known after apply)
       id                                   = (known after apply)
       instance_initiated_shutdown_behavior = (known after apply)
       instance_lifecycle                   = (known after apply)
       instance_state                       = (known after apply)
       instance_type                        = "t3.micro"
       ipv6_address_count                   = (known after apply)
       ipv6_addresses                       = (known after apply)
       key_name                             = "bastion-key"
       monitoring                           = (known after apply)
       outpost_arn                          = (known after apply)
       password_data                        = (known after apply)
       placement_group                      = (known after apply)
       placement_group_id                   = (known after apply)
       placement_partition_number           = (known after apply)
       primary_network_interface_id         = (known after apply)
       private_dns                          = (known after apply)
       private_ip                           = (known after apply)
       public_dns                           = (known after apply)
       public_ip                            = (known after apply)
       region                               = "eu-north-1"
       secondary_private_ips                = (known after apply)
       security_groups                      = (known after apply)
       source_dest_check                    = true
       spot_instance_request_id             = (known after apply)
       subnet_id                            = (known after apply)
       tags                                 = {
           "Name" = "Bastion-Host"
        }
       tags_all                             = {
           "Name"    = "Bastion-Host"
           "Project" = "Terraform AWS Multi VPC Architecture"
        }
       tenancy                              = (known after apply)
       user_data_base64                     = (known after apply)
       user_data_replace_on_change          = false
       vpc_security_group_ids               = (known after apply)

       capacity_reservation_specification (known after apply)

       cpu_options (known after apply)

       ebs_block_device (known after apply)

       enclave_options (known after apply)

       ephemeral_block_device (known after apply)

       instance_market_options (known after apply)

       maintenance_options (known after apply)

       metadata_options (known after apply)

       network_interface (known after apply)

       primary_network_interface (known after apply)

       private_dns_name_options (known after apply)

       root_block_device (known after apply)
    }

  # module.bastion.aws_key_pair.kp will be created
   resource "aws_key_pair" "kp" {
       arn             = (known after apply)
       fingerprint     = (known after apply)
       id              = (known after apply)
       key_name        = "bastion-key"
       key_name_prefix = (known after apply)
       key_pair_id     = (known after apply)
       key_type        = (known after apply)
       public_key      = (sensitive value)
       region          = "eu-north-1"
       tags_all        = {
           "Project" = "Terraform AWS Multi VPC Architecture"
        }
    }

  # module.bastion.local_file.ssh_key will be created
   resource "local_file" "ssh_key" {
       content              = (sensitive value)
       content_base64sha256 = (known after apply)
       content_base64sha512 = (known after apply)
       content_md5          = (known after apply)
       content_sha1         = (known after apply)
       content_sha256       = (known after apply)
       content_sha512       = (known after apply)
       directory_permission = "0777"
       file_permission      = "0400"
       filename             = "bastion_ssh_key.pem"
       id                   = (known after apply)
    }

  # module.bastion.tls_private_key.pk will be created
   resource "tls_private_key" "pk" {
       algorithm                     = "RSA"
       ecdsa_curve                   = "P224"
       id                            = (known after apply)
       private_key_openssh           = (sensitive value)
       private_key_pem               = (sensitive value)
       private_key_pem_pkcs8         = (sensitive value)
       public_key_fingerprint_md5    = (known after apply)
       public_key_fingerprint_sha256 = (known after apply)
       public_key_openssh            = (known after apply)
       public_key_pem                = (known after apply)
       rsa_bits                      = 4096
    }

  # module.iam_s3.aws_iam_instance_profile.ec2_profile will be created
   resource "aws_iam_instance_profile" "ec2_profile" {
       arn         = (known after apply)
       create_date = (known after apply)
       id          = (known after apply)
       name        = "app-server-instance-profile"
       name_prefix = (known after apply)
       path        = "/"
       role        = "s3-bucket-role-readonly"
       tags_all    = {
           "Project" = "Terraform AWS Multi VPC Architecture"
        }
       unique_id   = (known after apply)
    }

  # module.iam_s3.aws_iam_role.s3_bucket_role will be created
   resource "aws_iam_role" "s3_bucket_role" {
       arn                   = (known after apply)
       assume_role_policy    = jsonencode(
            {
               Statement = [
                   {
                       Action    = "sts:AssumeRole"
                       Effect    = "Allow"
                       Principal = {
                           Service = "ec2.amazonaws.com"
                        }
                       Sid       = ""
                    },
                ]
               Version   = "2012-10-17"
            }
        )
       create_date           = (known after apply)
       force_detach_policies = false
       id                    = (known after apply)
       managed_policy_arns   = (known after apply)
       max_session_duration  = 3600
       name                  = "s3-bucket-role-readonly"
       name_prefix           = (known after apply)
       path                  = "/"
       tags                  = {
           "tag-key" = "s3-bucket-role-readonly"
        }
       tags_all              = {
           "Project" = "Terraform AWS Multi VPC Architecture"
           "tag-key" = "s3-bucket-role-readonly"
        }
       unique_id             = (known after apply)

       inline_policy (known after apply)
    }

  # module.iam_s3.aws_iam_role_policy.s3_bucket_role_policy will be created
   resource "aws_iam_role_policy" "s3_bucket_role_policy" {
       id          = (known after apply)
       name        = "s3-bucket-role-policy"
       name_prefix = (known after apply)
       policy      = (known after apply)
       role        = (known after apply)
    }

  # module.iam_s3.aws_s3_bucket.this will be created
   resource "aws_s3_bucket" "this" {
       acceleration_status         = (known after apply)
       acl                         = (known after apply)
       arn                         = (known after apply)
       bucket                      = (known after apply)
       bucket_domain_name          = (known after apply)
       bucket_prefix               = (known after apply)
       bucket_region               = (known after apply)
       bucket_regional_domain_name = (known after apply)
       force_destroy               = false
       hosted_zone_id              = (known after apply)
       id                          = (known after apply)
       object_lock_enabled         = (known after apply)
       policy                      = (known after apply)
       region                      = "eu-north-1"
       request_payer               = (known after apply)
       tags                        = {
           "Name" = "Resources Bucket"
        }
       tags_all                    = {
           "Name"    = "Resources Bucket"
           "Project" = "Terraform AWS Multi VPC Architecture"
        }
       website_domain              = (known after apply)
       website_endpoint            = (known after apply)

       cors_rule (known after apply)

       grant (known after apply)

       lifecycle_rule (known after apply)

       logging (known after apply)

       object_lock_configuration (known after apply)

       replication_configuration (known after apply)

       server_side_encryption_configuration (known after apply)

       versioning (known after apply)

       website (known after apply)
    }

  # module.iam_s3.aws_s3_object.index will be created
   resource "aws_s3_object" "index" {
       acl                    = (known after apply)
       arn                    = (known after apply)
       bucket                 = (known after apply)
       bucket_key_enabled     = (known after apply)
       checksum_crc32         = (known after apply)
       checksum_crc32c        = (known after apply)
       checksum_crc64nvme     = (known after apply)
       checksum_sha1          = (known after apply)
       checksum_sha256        = (known after apply)
       content_type           = "text/html"
       etag                   = "24efd4453c9cfd15b73f377695f6ce27"
       force_destroy          = false
       id                     = (known after apply)
       key                    = "index.html"
       kms_key_id             = (known after apply)
       region                 = "eu-north-1"
       server_side_encryption = (known after apply)
       source                 = "./files/index.html"
       storage_class          = (known after apply)
       tags_all               = {
           "Project" = "Terraform AWS Multi VPC Architecture"
        }
       version_id             = (known after apply)
    }

  # module.iam_s3.random_string.suffix will be created
   resource "random_string" "suffix" {
       id          = (known after apply)
       length      = 10
       lower       = true
       min_lower   = 0
       min_numeric = 0
       min_special = 0
       min_upper   = 0
       number      = true
       numeric     = true
       result      = (known after apply)
       special     = false
       upper       = false
    }

  # module.management_vpc.aws_cloudwatch_log_group.vpc_log_group will be created
   resource "aws_cloudwatch_log_group" "vpc_log_group" {
       arn                         = (known after apply)
       deletion_protection_enabled = (known after apply)
       id                          = (known after apply)
       log_group_class             = (known after apply)
       name                        = "/aws/vpc-flow-logs/Management-VPC"
       name_prefix                 = (known after apply)
       region                      = "eu-north-1"
       retention_in_days           = 3
       skip_destroy                = false
       tags_all                    = {
           "Project" = "Terraform AWS Multi VPC Architecture"
        }
    }

  # module.management_vpc.aws_flow_log.main will be created
   resource "aws_flow_log" "main" {
       arn                      = (known after apply)
       iam_role_arn             = (known after apply)
       id                       = (known after apply)
       log_destination          = (known after apply)
       log_destination_type     = "cloud-watch-logs"
       log_format               = (known after apply)
       max_aggregation_interval = 600
       region                   = "eu-north-1"
       tags_all                 = {
           "Project" = "Terraform AWS Multi VPC Architecture"
        }
       traffic_type             = "ALL"
       vpc_id                   = (known after apply)
    }

  # module.management_vpc.aws_iam_role.vpc_flow_log_role will be created
   resource "aws_iam_role" "vpc_flow_log_role" {
       arn                   = (known after apply)
       assume_role_policy    = jsonencode(
            {
               Statement = [
                   {
                       Action    = "sts:AssumeRole"
                       Effect    = "Allow"
                       Principal = {
                           Service = "vpc-flow-logs.amazonaws.com"
                        }
                    },
                ]
               Version   = "2012-10-17"
            }
        )
       create_date           = (known after apply)
       force_detach_policies = false
       id                    = (known after apply)
       managed_policy_arns   = (known after apply)
       max_session_duration  = 3600
       name                  = "Management-VPC-flow-log-role"
       name_prefix           = (known after apply)
       path                  = "/"
       tags_all              = {
           "Project" = "Terraform AWS Multi VPC Architecture"
        }
       unique_id             = (known after apply)

       inline_policy (known after apply)
    }

  # module.management_vpc.aws_iam_role_policy.vpc_flow_log_policy will be created
   resource "aws_iam_role_policy" "vpc_flow_log_policy" {
       id          = (known after apply)
       name        = "Management-VPC-flow-log-policy"
       name_prefix = (known after apply)
       policy      = jsonencode(
            {
               Statement = [
                   {
                       Action   = [
                           "logs:CreateLogStream",
                           "logs:PutLogEvents",
                           "logs:DescribeLogGroups",
                           "logs:DescribeLogStreams",
                        ]
                       Effect   = "Allow"
                       Resource = "*"
                    },
                ]
               Version   = "2012-10-17"
            }
        )
       role        = (known after apply)
    }

  # module.management_vpc.aws_internet_gateway.igw will be created
   resource "aws_internet_gateway" "igw" {
       arn      = (known after apply)
       id       = (known after apply)
       owner_id = (known after apply)
       region   = "eu-north-1"
       tags     = {
           "Name" = "Management-VPC-igw"
        }
       tags_all = {
           "Name"    = "Management-VPC-igw"
           "Project" = "Terraform AWS Multi VPC Architecture"
        }
       vpc_id   = (known after apply)
    }

  # module.management_vpc.aws_route_table.rt_public will be created
   resource "aws_route_table" "rt_public" {
       arn              = (known after apply)
       id               = (known after apply)
       owner_id         = (known after apply)
       propagating_vgws = (known after apply)
       region           = "eu-north-1"
       route            = [
           {
               cidr_block                 = "0.0.0.0/0"
               gateway_id                 = (known after apply)
                9# (11 unchanged attributes hidden)
            },
        ]
       tags_all         = {
           "Project" = "Terraform AWS Multi VPC Architecture"
        }
       vpc_id           = (known after apply)
    }

  # module.management_vpc.aws_route_table_association.public_assoc[0] will be created
   resource "aws_route_table_association" "public_assoc" {
       id             = (known after apply)
       region         = "eu-north-1"
       route_table_id = (known after apply)
       subnet_id      = (known after apply)
    }

  # module.management_vpc.aws_subnet.public[0] will be created
   resource "aws_subnet" "public" {
       arn                                            = (known after apply)
       assign_ipv6_address_on_creation                = false
       availability_zone                              = "eu-north-1a"
       availability_zone_id                           = (known after apply)
       cidr_block                                     = "192.168.1.0/24"
       enable_dns64                                   = false
       enable_resource_name_dns_a_record_on_launch    = false
       enable_resource_name_dns_aaaa_record_on_launch = false
       id                                             = (known after apply)
       ipv6_cidr_block                                = (known after apply)
       ipv6_cidr_block_association_id                 = (known after apply)
       ipv6_native                                    = false
       map_public_ip_on_launch                        = true
       owner_id                                       = (known after apply)
       private_dns_hostname_type_on_launch            = (known after apply)
       region                                         = "eu-north-1"
       tags                                           = {
           "Name" = "Management-VPC-public-0"
        }
       tags_all                                       = {
           "Name"    = "Management-VPC-public-0"
           "Project" = "Terraform AWS Multi VPC Architecture"
        }
       vpc_id                                         = (known after apply)
    }

  # module.management_vpc.aws_vpc.main will be created
   resource "aws_vpc" "main" {
       arn                                  = (known after apply)
       cidr_block                           = "192.168.0.0/16"
       default_network_acl_id               = (known after apply)
       default_route_table_id               = (known after apply)
       default_security_group_id            = (known after apply)
       dhcp_options_id                      = (known after apply)
       enable_dns_hostnames                 = true
       enable_dns_support                   = true
       enable_network_address_usage_metrics = (known after apply)
       id                                   = (known after apply)
       instance_tenancy                     = "default"
       ipv6_association_id                  = (known after apply)
       ipv6_cidr_block                      = (known after apply)
       ipv6_cidr_block_network_border_group = (known after apply)
       main_route_table_id                  = (known after apply)
       owner_id                             = (known after apply)
       region                               = "eu-north-1"
       tags                                 = {
           "Name" = "Management-VPC"
        }
       tags_all                             = {
           "Name"    = "Management-VPC"
           "Project" = "Terraform AWS Multi VPC Architecture"
        }
    }

  # module.security_group.aws_security_group.alb-sg will be created
   resource "aws_security_group" "alb-sg" {
       arn                    = (known after apply)
       description            = "Managed by Terraform"
       egress                 = [
           {
               cidr_blocks      = [
                   "0.0.0.0/0",
                ]
               from_port        = 0
               ipv6_cidr_blocks = []
               prefix_list_ids  = []
               protocol         = "-1"
               security_groups  = []
               self             = false
               to_port          = 0
                9# (1 unchanged attribute hidden)
            },
        ]
       id                     = (known after apply)
       ingress                = [
           {
               cidr_blocks      = [
                   "0.0.0.0/0",
                ]
               from_port        = 80
               ipv6_cidr_blocks = []
               prefix_list_ids  = []
               protocol         = "tcp"
               security_groups  = []
               self             = false
               to_port          = 80
                9# (1 unchanged attribute hidden)
            },
        ]
       name                   = "alb-sg"
       name_prefix            = (known after apply)
       owner_id               = (known after apply)
       region                 = "eu-north-1"
       revoke_rules_on_delete = false
       tags_all               = {
           "Project" = "Terraform AWS Multi VPC Architecture"
        }
       vpc_id                 = (known after apply)
    }

  # module.security_group.aws_security_group.app-sg will be created
   resource "aws_security_group" "app-sg" {
       arn                    = (known after apply)
       description            = "Allow SSH from Bastion"
       egress                 = [
           {
               cidr_blocks      = [
                   "0.0.0.0/0",
                ]
               from_port        = 0
               ipv6_cidr_blocks = []
               prefix_list_ids  = []
               protocol         = "-1"
               security_groups  = []
               self             = false
               to_port          = 0
                9# (1 unchanged attribute hidden)
            },
        ]
       id                     = (known after apply)
       ingress                = [
           {
               cidr_blocks      = [
                   "192.168.0.0/16",
                ]
               from_port        = 22
               ipv6_cidr_blocks = []
               prefix_list_ids  = []
               protocol         = "tcp"
               security_groups  = []
               self             = false
               to_port          = 22
                9# (1 unchanged attribute hidden)
            },
           {
               cidr_blocks      = []
               from_port        = 80
               ipv6_cidr_blocks = []
               prefix_list_ids  = []
               protocol         = "tcp"
               security_groups  = (known after apply)
               self             = false
               to_port          = 80
                9# (1 unchanged attribute hidden)
            },
        ]
       name                   = "app-sg"
       name_prefix            = (known after apply)
       owner_id               = (known after apply)
       region                 = "eu-north-1"
       revoke_rules_on_delete = false
       tags                   = {
           "Name" = "app-sg"
        }
       tags_all               = {
           "Name"    = "app-sg"
           "Project" = "Terraform AWS Multi VPC Architecture"
        }
       vpc_id                 = (known after apply)
    }

  # module.security_group.aws_security_group.bastion-sg will be created
   resource "aws_security_group" "bastion-sg" {
       arn                    = (known after apply)
       description            = "Allow SSH from one IP adress"
       egress                 = [
           {
               cidr_blocks      = [
                   "0.0.0.0/0",
                ]
               from_port        = 0
               ipv6_cidr_blocks = []
               prefix_list_ids  = []
               protocol         = "-1"
               security_groups  = []
               self             = false
               to_port          = 0
                9# (1 unchanged attribute hidden)
            },
        ]
       id                     = (known after apply)
       ingress                = [
           {
               cidr_blocks      = [
                   "95.76.44.184/32",
                ]
               from_port        = 22
               ipv6_cidr_blocks = []
               prefix_list_ids  = []
               protocol         = "tcp"
               security_groups  = []
               self             = false
               to_port          = 22
                9# (1 unchanged attribute hidden)
            },
        ]
       name                   = "bastion-sg"
       name_prefix            = (known after apply)
       owner_id               = (known after apply)
       region                 = "eu-north-1"
       revoke_rules_on_delete = false
       tags                   = {
           "Name" = "bastion-sg"
        }
       tags_all               = {
           "Name"    = "bastion-sg"
           "Project" = "Terraform AWS Multi VPC Architecture"
        }
       vpc_id                 = (known after apply)
    }

Plan: 52 to add, 0 to change, 0 to destroy.

Changes to Outputs:
   SSH_to_Bastion = (known after apply)

```

</details>

---

## Cleanup

To avoid unnecessary AWS charges, destroy the infrastructure when finished:

```bash
terraform destroy

```