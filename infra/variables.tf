variable "report_port" {
  description = "Port used to access the report website"
  type        = number
  default     = 8800
}

variable "student_id_last4" {
  description = "Last four digits of the student ID"
  type        = string
}
