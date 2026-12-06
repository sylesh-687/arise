variable "instances" {

  type = map(object({
    instance_type    = string
    root_volume_type = string
    root_volume_size = number
    root_volume_iops = optional(number)
    key_name         = string
    protected        = optional(bool, false)
    subnet_id        = optional(string)
    tags             = optional(map(string), {})
  }))

  validation {
    condition     = length(var.instances) == 5
    error_message = "The assignment requires exactly 5 instances."
  }

  validation {
    condition = length(distinct([
      for instance in values(var.instances) : instance.instance_type
    ])) == length(var.instances)
    error_message = "Each instance must use a different instance_type."
  }

  validation {
    condition = length(distinct([
      for instance in values(var.instances) : instance.root_volume_type
    ])) == length(var.instances)
    error_message = "Each instance must use a different root_volume_type."
  }

  validation {
    condition = length(distinct([
      for instance in values(var.instances) : instance.root_volume_size
    ])) == length(var.instances)
    error_message = "Each instance must use a different root_volume_size."
  }

  validation {
    condition = length(distinct([
      for instance in values(var.instances) : instance.key_name
    ])) == length(var.instances)
    error_message = "Each instance must use a different key pair."
  }

  validation {

    condition = alltrue([
      for instance in values(var.instances) : contains(["gp2", "gp3", "io1", "io2", "standard"], instance.root_volume_type)
    ])
    error_message = "root_volume_type must be a bootable EBS type: gp2, gp3, io1, io2 or standard."
  }

  validation {
    condition = anytrue([
      for instance in values(var.instances) : contains(
        ["io1", "io2"], instance.root_volume_type
      )
    ])

    error_message = "At least one instance must use io1 or io2 storage."

  }

  validation {
    condition = alltrue([
      for i in values(var.instances) : !contains(["io1", "io2"], i.root_volume_type) || i.root_volume_iops != null
    ])
    error_message = "root_volume_iops must be set for io1/io2 volumes."
  }

  validation {
    condition     = length([for i in values(var.instances) : i if i.protected]) == 1
    error_message = "Exactly one instance must be marked protected = true."
  }

}


variable "region" {
  description = "AWS region to deploy into."
  type        = string
  default     = "us-east-1"
}

variable "tags" {
  description = "Tags applied to every instance. Must include Environment and Owner. Name is added automatically from the instance's map key."
  type        = map(string)

  validation {
    condition     = alltrue([for k in ["Environment", "Owner"] : length(trimspace(lookup(var.tags, k, ""))) > 0])
    error_message = "tags must include non-empty Environment and Owner values."
  }

  validation {
    condition     = !contains(keys(var.tags), "Name")
    error_message = "Do not set Name in tags - it is taken from each instance's map key."
  }
}


variable "ami_id" {
  description = "AMI to use."
  type        = string
  default     = null
}
