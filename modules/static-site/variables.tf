variable "product" {
  type        = string
  description = "SaaS product. Part of every resource name."

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.product))
    error_message = "product must contain only lowercase letters, numbers and hyphens."
  }
}

variable "environment" {
  type        = string
  description = "Environment, dev or prod. Part of every resource name."
}

variable "force_destroy" {
  type        = bool
  description = "Allows destroying the bucket even when it contains files."
  default     = false
}

variable "price_class" {
  type        = string
  description = "Set of CloudFront locations. PriceClass_100 uses North America and Europe."
  default     = "PriceClass_100"
}

variable "domain_names" {
  type        = list(string)
  description = "Custom domain names of the distribution. Empty uses the CloudFront domain."
  default     = []
}

variable "certificate_arn" {
  type        = string
  description = "ARN of the ACM certificate in us-east-1. Required when domain_names is not empty."
  default     = null

  validation {
    condition     = length(var.domain_names) == 0 || var.certificate_arn != null
    error_message = "certificate_arn is required when domain_names is not empty."
  }
}

variable "dns_zone_id" {
  type        = string
  description = "Route 53 zone where the alias records of domain_names are created. Null creates no records."
  default     = null
}

variable "api_origin_domain_name" {
  type        = string
  description = "DNS name of the backend. When set, API routing is created."
  default     = null
}

variable "api_path_pattern" {
  type        = string
  description = "Path pattern forwarded to the backend."
  default     = "/api/*"
}

variable "api_origin_protocol_policy" {
  type        = string
  description = "Protocol used to reach the backend: https-only or http-only."
  default     = "https-only"

  validation {
    condition     = contains(["http-only", "https-only"], var.api_origin_protocol_policy)
    error_message = "api_origin_protocol_policy must be http-only or https-only."
  }
}

variable "spa_path_prefixes" {
  type        = list(string)
  description = "Path prefixes whose routes are resolved in the browser. Any extensionless path under a prefix is served the prefix index.html."
  default     = []

  validation {
    condition     = alltrue([for p in var.spa_path_prefixes : startswith(p, "/") && endswith(p, "/") && p != "/"])
    error_message = "Each spa_path_prefixes entry must start and end with / and cannot be / alone."
  }
}

variable "page_paths" {
  type        = list(string)
  description = "Directories of the site that hold a page. When not empty, any other extensionless path outside spa_path_prefixes is served not_found_path."
  default     = []

  validation {
    condition     = alltrue([for p in var.page_paths : startswith(p, "/") && endswith(p, "/") && p != "/"])
    error_message = "Each page_paths entry must start and end with / and cannot be / alone."
  }
}

variable "not_found_path" {
  type        = string
  description = "Object served for extensionless paths that match no page when page_paths is not empty."
  default     = "/404.html"

  validation {
    condition     = startswith(var.not_found_path, "/")
    error_message = "not_found_path must start with /."
  }
}
