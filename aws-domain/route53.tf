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

# ImprovMX email forwarding
resource "aws_route53_record" "tinyclover_mx" {
  zone_id = aws_route53_zone.domains["tinyclover.com"].zone_id
  name    = "tinyclover.com"
  type    = "MX"
  ttl     = 3600
  records = ["10 mx1.improvmx.com", "20 mx2.improvmx.com"]
}

# Route 53 keeps one TXT set per name, so SPF shares it with Google site verification
import {
  to = aws_route53_record.tinyclover_txt
  id = "${aws_route53_zone.domains["tinyclover.com"].zone_id}_tinyclover.com_TXT"
}

resource "aws_route53_record" "tinyclover_txt" {
  zone_id = aws_route53_zone.domains["tinyclover.com"].zone_id
  name    = "tinyclover.com"
  type    = "TXT"
  ttl     = 300
  records = [
    "google-site-verification=UAWWoqvjm7vrJ_IrTe2l0iCNrgzILfDkrs_0Za5HCaQ",
    "v=spf1 include:spf.improvmx.com ~all",
  ]
}
