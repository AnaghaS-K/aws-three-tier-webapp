resource "aws_sns_topic" "billing" {
  name = "billing-alerts"
}
resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.billing.arn
  protocol  = "email"
  endpoint  = "you@example.com"
}
resource "aws_cloudwatch_metric_alarm" "billing" {
  alarm_name          = "billing-over-1-dollar"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "EstimatedCharges"
  namespace           = "AWS/Billing"
  period              = 21600
  statistic           = "Maximum"
  threshold           = 1
  alarm_actions       = [aws_sns_topic.billing.arn]
  dimensions          = { Currency = "USD" }
}