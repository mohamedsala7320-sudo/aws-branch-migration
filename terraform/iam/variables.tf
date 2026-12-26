# username => group. Add or remove users here only.
variable "users" {
  type = map(string)
  default = {
    "omar.it"     = "IT-Admins"
    "ali.dev"     = "Developers"
    "sara.hr"     = "HR"
    "mona.fin"    = "Finance"
    "karim.audit" = "Auditors"
  }

  validation {
    condition = alltrue([
      for g in values(var.users) :
      contains(["IT-Admins", "Developers", "HR", "Finance", "Auditors"], g)
    ])
    error_message = "Unknown group name."
  }
}
