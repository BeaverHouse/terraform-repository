# IAM Policy for DNS management (ExternalDNS + cert-manager)
data "aws_iam_policy_document" "dns_manager_policy" {
  # Record access, only in the zones this module manages
  statement {
    effect = "Allow"
    actions = [
      "route53:ChangeResourceRecordSets",
      "route53:ListResourceRecordSets"
    ]
    resources = [for zone in aws_route53_zone.domains : zone.arn]
  }

  # Zone lookup, which Route 53 cannot limit to a zone
  statement {
    effect = "Allow"
    actions = [
      "route53:ListHostedZones",
      "route53:ListHostedZonesByName"
    ]
    resources = ["*"]
  }

  # Status of a submitted change, which cert-manager waits on
  statement {
    effect    = "Allow"
    actions   = ["route53:GetChange"]
    resources = ["arn:aws:route53:::change/*"]
  }
}

# IAM User for DNS management (ExternalDNS + cert-manager)
resource "aws_iam_user" "dns_manager_user" {
  name = "dns-manager-user"
  path = "/"

  tags = merge(var.tags, {
    Name    = "dns-manager-user"
    Purpose = "ExternalDNS and cert-manager"
  })
}

# IAM Policy attachment
resource "aws_iam_user_policy" "dns_manager_policy" {
  name   = "dns-manager-policy"
  user   = aws_iam_user.dns_manager_user.name
  policy = data.aws_iam_policy_document.dns_manager_policy.json
}

# Retired key, kept active until both clusters use the 2612 key
resource "aws_iam_access_key" "dns_manager_access_key" {
  user = aws_iam_user.dns_manager_user.name
}

# IAM Access Key for the user
resource "aws_iam_access_key" "dns_manager_access_key_2612" {
  user = aws_iam_user.dns_manager_user.name
}

output "dns_manager_access_key_id" {
  description = "Access Key ID for DNS management user"
  value       = aws_iam_access_key.dns_manager_access_key_2612.id
}

output "dns_manager_secret_access_key" {
  description = "Secret Access Key for DNS management user"
  value       = aws_iam_access_key.dns_manager_access_key_2612.secret
  sensitive   = true
}