# Arquitectura

## Visión general

Arquitectura de referencia para una carga “clásica” + serverless:

- **VPC** con subnets públicas (ALB) y privadas (EC2/RDS).
- **S3** para datos y artefactos.
- **RDS PostgreSQL** como datastore transaccional.
- **Lambda** para procesamiento asíncrono (p. ej. eventos de S3).
- **CloudTrail** para auditoría.
- **CloudWatch** para logs/métricas/alertas/dashboards.
- **CodePipeline/CodeBuild** para CI.

## Diagrama

```mermaid
flowchart LR
  dev[Developer_Git] --> pipeline[CodePipeline]
  pipeline --> build[CodeBuild]
  build --> artifacts[S3_Artifacts]

  subgraph vpc [VPC]
    subgraph public [Public_Subnets]
      alb[ALB]
    end
    subgraph private [Private_Subnets]
      asg[EC2_ASG_App]
      rds[RDS_Postgres]
    end
  end

  alb --> asg
  asg --> rds
  asg --> s3[S3_Data]
  s3 --> lambda[Lambda_Processor]

  asg --> cw[CloudWatch]
  lambda --> cw
  cloudtrail[CloudTrail] --> s3
```

## Stacks CloudFormation

Orden recomendado (outputs alimentan inputs):

1. `00-foundation.yaml` (KMS + IAM)
2. `10-network.yaml` (VPC/subnets/endpoints)
3. `20-storage.yaml` (S3)
4. `30-data-rds.yaml` (RDS)
5. `40-compute-ec2.yaml` (ALB + ASG)
6. `50-serverless-lambda.yaml` (Lambda)
7. `60-audit-cloudtrail.yaml` (CloudTrail)
8. `70-monitoring-cloudwatch.yaml` (CloudWatch)
9. `80-cicd-codepipeline.yaml` (CI/CD)

## Límites y decisiones

- **NAT Gateway omitido** por coste; se documenta para labs.
- Secretos en plantillas son **placeholders**. En real: Secrets Manager/SSM SecureString + rotación.
- El ALB es HTTP por simplicidad; en real: HTTPS con ACM + redirect.

