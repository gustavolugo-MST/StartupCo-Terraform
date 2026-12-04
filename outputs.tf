output "company_directory" {
  description = "Created IAM users and their departments"
  value = {
    (aws_iam_user.mickey_mouse.name)   = aws_iam_group.Developers.name
    (aws_iam_user.donald_duck.name)    = aws_iam_group.Developers.name
    (aws_iam_user.goofy_goof.name)     = aws_iam_group.Developers.name
    (aws_iam_user.minnie_mouse.name)   = aws_iam_group.Developers.name
    (aws_iam_user.buzz_lightyear.name) = aws_iam_group.Operations.name
    (aws_iam_user.woody_pride.name)    = aws_iam_group.Operations.name
    (aws_iam_user.scrooge_mcduck.name) = aws_iam_group.Finance.name
    (aws_iam_user.belle_french.name)   = aws_iam_group.Data_Analyst.name
    (aws_iam_user.ariel_triton.name)   = aws_iam_group.Data_Analyst.name
    (aws_iam_user.mulan_fa.name)       = aws_iam_group.Data_Analyst.name
  }
}