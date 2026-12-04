locals {
  domains = [
    "haulrest.me",
    "tinyclover.com",
    "batorment.com"
  ]
}

# Route53 Hosted Zones
resource "aws_route53_zone" "domains" {
  for_each = toset(local.domains)
  name     = each.value

  tags = merge(var.tags, {
    Name = each.value
    Type = "hosted-zone"
  })
}

# OKE gateway load balancer (tiny-clover/api-gateway-nginx)
resource "aws_route53_record" "batorment_apex" {
  zone_id = aws_route53_zone.domains["batorment.com"].zone_id
  name    = "batorment.com"
  type    = "A"
  ttl     = 300
  records = ["168.107.56.106"]
}
