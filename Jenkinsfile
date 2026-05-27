pipeline {
  agent any

  options {
    timestamps()
    disableConcurrentBuilds()
  }

  environment {
    TF_IN_AUTOMATION = "true"
    TF_INPUT = "false"
    TF_DIR = "infra/terraform/live/dev"
  }

  stages {
    stage('Checkout') {
      steps {
        checkout scm
      }
    }

    stage('Terraform fmt (check)') {
      steps {
        dir("${env.TF_DIR}") {
          sh 'terraform fmt -check -recursive'
        }
      }
    }

    stage('Terraform init') {
      steps {
        dir("${env.TF_DIR}") {
          sh 'terraform init -input=false'
        }
      }
    }

    stage('Terraform validate') {
      steps {
        dir("${env.TF_DIR}") {
          sh 'terraform validate'
        }
      }
    }

    stage('Terraform plan') {
      steps {
        dir("${env.TF_DIR}") {
          sh 'terraform plan -no-color -out=tfplan'
        }
      }
    }

    stage('Terraform apply (main only)') {
      when {
        branch 'main'
      }
      steps {
        input message: 'Apply Terraform to dev?', ok: 'Apply'
        dir("${env.TF_DIR}") {
          sh 'terraform apply -auto-approve tfplan'
        }
      }
    }
  }
}

