variable "create_oidc_provider" {
  description = "Create the GitHub OIDC provider once per AWS account"
  type        = bool
  default     = false
}

variable "role_name" {
  description = "IAM role name assumed by GitHub Actions"
  type        = string
}

variable "allowed_subjects" {
  description = "GitHub OIDC sub claims allowed to assume this role"
  type        = list(string)
}

variable "subject_condition_operator" {
  description = "IAM condition operator for sub matching (StringEquals or StringLike)"
  type        = string
  default     = "StringEquals"
  validation {
    condition     = contains(["StringEquals", "StringLike"], var.subject_condition_operator)
    error_message = "subject_condition_operator must be StringEquals or StringLike."
  }
}

variable "managed_policy_arns" {
  description = "Managed IAM policy ARNs to attach"
  type        = list(string)
  default     = []
}

variable "inline_policy_json" {
  description = "Optional JSON policy scoped to workload-specific resources"
  type        = string
  default     = null
}

variable "max_session_duration" {
  description = "Maximum STS session duration in seconds"
  type        = number
  default     = 3600
}

variable "tags" {
  description = "Tags applied to IAM resources"
  type        = map(string)
  default     = {}
}
