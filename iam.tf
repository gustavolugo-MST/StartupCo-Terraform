# User Groups
resource "aws_iam_group" "Developers" {
  name = "Developers"
  path = "/users/"
}
resource "aws_iam_group" "Operations" {
  name = "Operations"
  path = "/users/"
}
resource "aws_iam_group" "Data_Analyst" {
  name = "Data_Analyst"
  path = "/users/"
}
resource "aws_iam_group" "Finance" {
  name = "Finance"
  path = "/users/"
}

# StartupCo Employees
resource "aws_iam_user" "mickey_mouse" { name = "mickey.mouse" }
resource "aws_iam_user" "ariel_triton" { name = "ariel.triton" }
resource "aws_iam_user" "belle_french" { name = "belle.french" }
resource "aws_iam_user" "buzz_lightyear" { name = "buzz.lightyear" }
resource "aws_iam_user" "donald_duck" { name = "donald.duck" }
resource "aws_iam_user" "goofy_goof" { name = "goofy.goof" }
resource "aws_iam_user" "minnie_mouse" { name = "minnie.mouse" }
resource "aws_iam_user" "mulan_fa" { name = "mulan.fa" }
resource "aws_iam_user" "scrooge_mcduck" { name = "scrooge.mcduck" }
resource "aws_iam_user" "woody_pride" { name = "woody.pride" }

resource "aws_iam_group_membership" "Developers_Team" {
  name = "Developers-group-membership" # Required internal identifier

  group = aws_iam_group.Developers.name # Resolves to Developers

  users = [
    aws_iam_user.mickey_mouse.name,
    aws_iam_user.donald_duck.name,
    aws_iam_user.goofy_goof.name,
    aws_iam_user.minnie_mouse.name,
  ]
}

resource "aws_iam_group_membership" "Operations_Team" {
  name = "Operations-group-membership" # Required internal identifier

  group = aws_iam_group.Operations.name # Resolves to Operations

  users = [
    aws_iam_user.buzz_lightyear.name,
    aws_iam_user.woody_pride.name,
  ]
}

resource "aws_iam_group_membership" "Finance_Team" {
  name = "Finance-group-membership" # Required internal identifier

  group = aws_iam_group.Finance.name # Resolves to Finance

  users = [
    aws_iam_user.scrooge_mcduck.name,
  ]
}

resource "aws_iam_group_membership" "Data_Analyst_Team" {
  name = "data-analyst-group-membership" # Required internal identifier

  group = aws_iam_group.Data_Analyst.name # Resolves to Data Anlyst

  users = [
    aws_iam_user.belle_french.name,
    aws_iam_user.ariel_triton.name,
    aws_iam_user.mulan_fa.name,
  ]
}

# Developrs - Attach an AWS managed policy 
resource "aws_iam_group_policy_attachment" "dev_ec2_full" {
  group      = aws_iam_group.Developers.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2FullAccess"
}
resource "aws_iam_group_policy_attachment" "dev_s3_full" {
  group      = aws_iam_group.Developers.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3FullAccess"
}
resource "aws_iam_group_policy_attachment" "dev_CloudWatchLogsReadOnlyAccess" {
  group      = aws_iam_group.Developers.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchLogsReadOnlyAccess"
}
resource "aws_iam_group_policy_attachment" "dev_RequireMFA" {
  group      = aws_iam_group.Developers.name
  policy_arn = aws_iam_policy.require_mfa.arn
}

# Operations - Attach an AWS managed policy 
resource "aws_iam_group_policy_attachment" "ops_ec2_full" {
  group      = aws_iam_group.Operations.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2FullAccess"
}
resource "aws_iam_group_policy_attachment" "ops_rds_full" {
  group      = aws_iam_group.Operations.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonRDSFullAccess"
}
resource "aws_iam_group_policy_attachment" "ops_CloudWatchFullAccessV2" {
  group      = aws_iam_group.Operations.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchFullAccessV2"
}
resource "aws_iam_group_policy_attachment" "ops_ssm_full" {
  group      = aws_iam_group.Operations.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMFullAccess"
}
resource "aws_iam_group_policy_attachment" "ops_RequireMFA" {
  group      = aws_iam_group.Operations.name
  policy_arn = aws_iam_policy.require_mfa.arn
}
# Data Analyst - Attach an AWS managed policy 
resource "aws_iam_group_policy_attachment" "data_analyst_rds_readonly" {
  group      = aws_iam_group.Data_Analyst.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonRDSReadOnlyAccess"
}
resource "aws_iam_group_policy_attachment" "data_analyst_s3_readonly" {
  group      = aws_iam_group.Data_Analyst.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"
}
resource "aws_iam_group_policy_attachment" "data_analyst_RequireMFA" {
  group      = aws_iam_group.Data_Analyst.name
  policy_arn = aws_iam_policy.require_mfa.arn
}
# Finance - Attach an AWS managed policy 
resource "aws_iam_group_policy_attachment" "fin_billing" {
  group      = aws_iam_group.Finance.name
  policy_arn = "arn:aws:iam::aws:policy/job-function/Billing"
}
resource "aws_iam_group_policy_attachment" "Fin_ReadOnlyAccess" {
  group      = aws_iam_group.Finance.name
  policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}
resource "aws_iam_group_policy_attachment" "Fin_RequireMFA" {
  group      = aws_iam_group.Finance.name
  policy_arn = aws_iam_policy.require_mfa.arn
}
resource "aws_iam_policy" "require_mfa" {
  name        = "RequireMFA"
  description = "Denies all actions except MFA management unless MFA is enabled"
  policy      = file("${path.module}/require-mfa.json")
}
resource "aws_iam_account_password_policy" "Password_Policy" {
  minimum_password_length        = 12
  require_lowercase_characters   = true
  require_numbers                = true
  require_uppercase_characters   = true
  require_symbols                = true
  allow_users_to_change_password = true
  max_password_age               = 90
  password_reuse_prevention      = 5
}
