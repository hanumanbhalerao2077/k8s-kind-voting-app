variable "aws_region" {
  description = "AWS region where the voting application infrastructure is provisioned."
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Deployment environment used for validation and resource tagging."
  type        = string
  default     = "dev"
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be dev, staging, or prod."
  }
}

variable "instance_type" {
  description = "EC2 instance type used to host the Kind cluster."
  type        = string
  default     = "t3.large"
}

variable "instance_count" {
  description = "Number of EC2 instances to create for the Kind host."
  type        = number
  default     = 1
  validation {
    condition     = floor(var.instance_count) == var.instance_count && var.instance_count >= 1 && var.instance_count <= 3
    error_message = "Instance count must be between 1 and 3."
  }
}

variable "key_pair_name" {
  description = "AWS EC2 key pair name used for SSH access."
  type        = string
  validation {
    condition     = length(trimspace(var.key_pair_name)) > 0
    error_message = "Key pair name must not be empty."
  }
}

variable "allowed_ssh_cidr" {
  description = "IPv4 CIDR blocks permitted to access SSH. Restrict this to trusted addresses."
  type        = list(string)
  default     = ["0.0.0.0/0"] # Change to your IP for security
  validation {
    condition = length(var.allowed_ssh_cidr) > 0 && alltrue([
      for cidr in var.allowed_ssh_cidr :
      can(regex("^([0-9]{1,3}\\.){3}[0-9]{1,3}/[0-9]{1,2}$", cidr)) && can(cidrhost(cidr, 0))
    ])
    error_message = "Allowed SSH CIDRs must be a non-empty list of valid IPv4 CIDRs."
  }
}

variable "allowed_public_cidr" {
  description = "IPv4 CIDR blocks permitted to access public application and Kubernetes endpoints."
  type        = list(string)
  default     = ["0.0.0.0/0"]
  validation {
    condition = length(var.allowed_public_cidr) > 0 && alltrue([
      for cidr in var.allowed_public_cidr :
      can(regex("^([0-9]{1,3}\\.){3}[0-9]{1,3}/[0-9]{1,2}$", cidr)) && can(cidrhost(cidr, 0))
    ])
    error_message = "Allowed public CIDRs must be a non-empty list of valid IPv4 CIDRs."
  }
}

variable "root_volume_size" {
  description = "Root EBS volume size in GiB."
  type        = number
  default     = 50
  validation {
    condition     = floor(var.root_volume_size) == var.root_volume_size && var.root_volume_size >= 20 && var.root_volume_size <= 16384
    error_message = "Root volume size must be between 20 and 16384 GiB."
  }
}

variable "docker_version" {
  description = "Docker version to install"
  type        = string
  default     = "latest"
}

variable "kubectl_version" {
  description = "kubectl version to install"
  type        = string
  default     = "latest"
}

variable "kind_version" {
  description = "Kind version to install"
  type        = string
  default     = "latest"
}

variable "enable_monitoring" {
  description = "Enable Prometheus and Grafana deployment"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Additional tags applied to taggable resources."
  type        = map(string)
  default     = {}
}
