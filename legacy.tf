# __generated__ by Terraform
# Please review these resources and move them into your main configuration files.

# __generated__ by Terraform
resource "aws_instance" "legacy" {
  ami                                  = "ami-03bb220679d2049ac"
  associate_public_ip_address          = true
  availability_zone                    = "us-east-1a"
  disable_api_stop                     = false
  disable_api_termination              = false
  ebs_optimized                        = true
  force_destroy                        = false
  hibernation                          = false
  host_id                              = ""
  iam_instance_profile                 = ""
  instance_initiated_shutdown_behavior = "stop"
  instance_type                        = "t3.micro"
  ipv6_addresses                       = []
  key_name                             = ""
  monitoring                           = false
  placement_group_id                   = ""
  placement_partition_number           = 0
  private_ip                           = "172.31.9.182"
  region                               = "us-east-1"
  secondary_private_ips                = []
  security_groups                      = ["launch-wizard-5"]
  source_dest_check                    = true
  subnet_id                            = "subnet-0d25d09b4d31d20bf"
  tags = {
    Name = "cloudhub221-legacy-manuel"
  }
  tags_all = {
    Entreprise       = "CloudHub221"
    GereParTerraform = true
    Owner            = "MM-THIAM"
  }
  tenancy                     = "default"
  user_data                   = null
  user_data_replace_on_change = null
  volume_tags                 = null
  vpc_security_group_ids      = ["sg-029138a8a6766a5ac"]
  capacity_reservation_specification {
    capacity_reservation_preference = "open"
  }
  cpu_options {
    core_count       = 1
    threads_per_core = 2
  }
  credit_specification {
    cpu_credits = "unlimited"
  }
  enclave_options {
    enabled = false
  }
  maintenance_options {
    auto_recovery = "default"
  }
  metadata_options {
    http_endpoint               = "enabled"
    http_protocol_ipv6          = "disabled"
    http_put_response_hop_limit = 2
    http_tokens                 = "required"
    instance_metadata_tags      = "disabled"
  }
  private_dns_name_options {
    enable_resource_name_dns_a_record    = true
    enable_resource_name_dns_aaaa_record = false
    hostname_type                        = "ip-name"
  }
  root_block_device {
    delete_on_termination = true
    encrypted             = false
    iops                  = 3000
    kms_key_id            = ""
    tags                  = {}
    throughput            = 125
    volume_size           = 8
    volume_type           = "gp3"
  }

}
