resource "aws_sns_topic" "alert" {
  name = "alerts"
}

resource "aws_sns_topic_subscription" "alerts_subscription" {
  topic_arn = aws_sns_topic.alert.arn
  protocol = "https"
  endpoint = "https://events.eu.pagerduty.com/integration/d2e42a478ac0440ad19dbf44a39c41a2/enqueue"
}

resource "aws_cloudwatch_metric_alarm" "monthly_cost_projection" {
  alarm_name = "MonthlyCostProjection"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods = 1
  metric_name = "EstimatedCharges"
  namespace = "AWS/Billing"
  period = 43200
  statistic = "Maximum"
  threshold = 2
  alarm_description = "Triggered when monthly cost projection exceeds USD 2"
  alarm_actions = [aws_sns_topic.alerts.arn]
}

resource "aws_cloudwatch_metric_alarm" "lambda_invocation_error" {
  alarm_name = "LambdaInvocationError"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods = 1
  metric_name = "Errors"
  namespace = "AWS/Lambda"
  period = 3600
  statistic = "SUM"
  threshold = 1
  alarm_description = "Alarm for lambda function invocation error"
  dimensions = {
    FunctionName = var.lambda_function_name
  }
  alarm_actions = [ aws_sns_topic.alerts.arn ]
}