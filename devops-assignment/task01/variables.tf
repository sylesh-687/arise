variable "region" {
  description = "AWS region to deploy into."
  type        = string
  default     = "us-east-1"
}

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
}

variable "tags" {
  description = "Tags for every instance. Must contain Environment and Owner; Name is added from the instance key."
  type        = map(string)
}

variable "ami_id" {
  type    = string
  default = null
}
