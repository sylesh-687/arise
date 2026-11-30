variable "instances" {
  description = "instances map"
  type = map(object({
    instance_type          = string
    key_name               = string
    public_key             = optional(string)
    root_volume_type       = string
    root_volume_size       = number
    root_volume_iops       = optional(number)
    root_volume_throughput = optional(number)
    ami_id                 = optional(string)
    subnet_id              = optional(string)
    prevent_destroy        = optional(bool, false)
    tags                   = optional(map(string), {})
  }))

  validation {
    condition     = length(var.instances) > 0
    error_message = "At least one instance must be defined."
  }

  validation {
    condition = alltrue([
      for i in values(var.instances) :
      contains(["gp2", "gp3", "io1", "io2", "standard"], i.root_volume_type)
    ])
    error_message = "root_volume_type must be one of gp2, gp3, io1, io2, standard (st1/sc1 cannot be boot volumes)."
  }

  validation {
    condition = alltrue([
      for i in values(var.instances) :
      !contains(["io1", "io2"], i.root_volume_type) || i.root_volume_iops != null
    ])
    error_message = "root_volume_iops is required when root_volume_type is io1 or io2."
  }

  validation {
    condition = alltrue([
      for i in values(var.instances) :
      i.root_volume_throughput == null || i.root_volume_type == "gp3"
    ])
    error_message = "root_volume_throughput can only be set for gp3 volumes."
  }

  validation {
    condition = anytrue([
      for i in values(var.instances) : contains(["io1", "io2"], i.root_volume_type)
    ])
    error_message = "At least one instance must use io1 or io2 provisioned-IOPS storage."
  }

  validation {
    condition     = length(distinct([for i in values(var.instances) : i.key_name])) == length(var.instances)
    error_message = "Each instance must use a different key pair (key_name values must be unique)."
  }
}

variable "environment" {
  description = "Value for the Environment tag on every instance."
  type        = string

  validation {
    condition     = length(trimspace(var.environment)) > 0
    error_message = "environment must not be empty."
  }
}

variable "owner" {
  description = "Value for the Owner tag on every instance."
  type        = string

  validation {
    condition     = length(trimspace(var.owner)) > 0
    error_message = "owner must not be empty."
  }
}

variable "default_ami_id" {
  description = "AMI used when an instance does not set ami_id. If null, the latest Amazon Linux 2023 x86_64 AMI is looked up via SSM."
  type        = string
  default     = null
}

variable "subnet_id" {
  description = "Default subnet for instances that don't set subnet_id. If null, AWS uses a default subnet of the default VPC."
  type        = string
  default     = null
}

variable "vpc_security_group_ids" {
  description = "Security groups attached to every instance. Empty = the VPC's default security group."
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Extra tags applied to every instance. Name, Environment and Owner always win over these."
  type        = map(string)
  default     = {}
}
