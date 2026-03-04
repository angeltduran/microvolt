#!/usr/bin/env bash
# Core OpenTelemetry API and SDK
go install go.opentelemetry.io/otel@latest
go install go.opentelemetry.io/otel/sdk@latest

# OTLP Exporter (for sending to collectors)
go install go.opentelemetry.io/otel/exporters/otlp/otlptrace@latest
go install go.opentelemetry.io/otel/exporters/otlp/otlptrace/otlptracegrpc@latest

# HTTP instrumentation
go install go.opentelemetry.io/contrib/instrumentation/net/http/otelhttp@latest

# Stdout exporter (for debugging)
go install go.opentelemetry.io/otel/exporters/stdout/stdouttrace@latest

# Trace and resource packages
go install go.opentelemetry.io/otel/trace@latest
go install go.opentelemetry.io/otel/sdk/resource@latest
go install go.opentelemetry.io/otel/semconv@latest