// ============================================================
//  Jenkinsfile — Karate API Automation Framework
//  Author: Aftab Sayyad — QA Automation Engineer
//
//  Stages:
//    1. Checkout
//    2. Setup & Validate
//    3. Run Smoke Tests
//    4. Run Full Regression
//    5. Publish Reports
//    6. Notify
// ============================================================

pipeline {

    agent any

    tools {
        maven 'Maven-3.9'
        jdk   'JDK-11'
    }

    parameters {
        choice(
            name:        'ENVIRONMENT',
            choices:     ['dev', 'qa', 'prod'],
            description: 'Target environment to run tests against'
        )
        choice(
            name:        'TEST_SUITE',
            choices:     ['regression', 'smoke', 'negative', 'auth', 'data-driven'],
            description: 'Test suite / tag to execute'
        )
        booleanParam(
            name:         'PARALLEL',
            defaultValue: true,
            description:  'Run tests in parallel (4 threads)'
        )
    }

    environment {
        MAVEN_OPTS     = '-Xmx1024m'
        REPORT_DIR     = 'target/karate-reports'
        TIMESTAMP      = sh(script: 'date +%Y%m%d_%H%M%S', returnStdout: true).trim()
    }

    stages {

        // ── Stage 1: Checkout ──────────────────────────────────
        stage('Checkout') {
            steps {
                echo '📥 Checking out source code...'
                checkout scm
                sh 'echo "Branch: $(git branch --show-current)"'
                sh 'echo "Commit: $(git log --oneline -1)"'
            }
        }

        // ── Stage 2: Validate & Setup ──────────────────────────
        stage('Validate & Setup') {
            steps {
                echo '🔍 Validating Maven project...'
                sh 'mvn --version'
                sh 'java -version'
                sh 'mvn validate -q'
                sh 'mvn dependency:resolve -q'
                echo '✔ Dependencies resolved successfully'
            }
        }

        // ── Stage 3: Smoke Tests (fast feedback) ──────────────
        stage('Smoke Tests') {
            when {
                expression { params.TEST_SUITE == 'regression' || params.TEST_SUITE == 'smoke' }
            }
            steps {
                echo '🚀 Running smoke tests for fast feedback...'
                sh """
                    mvn test \
                        -Denv=${params.ENVIRONMENT} \
                        -Dkarate.options="--tags @smoke" \
                        -DforkCount=2 \
                        -q
                """
            }
            post {
                failure {
                    echo '❌ Smoke tests failed — blocking full regression'
                    error('Smoke test failure — pipeline stopped')
                }
                success {
                    echo '✅ Smoke tests passed — proceeding to full regression'
                }
            }
        }

        // ── Stage 4: Full Test Suite ───────────────────────────
        stage('Full Test Suite') {
            steps {
                echo "🧪 Running ${params.TEST_SUITE} suite on ${params.ENVIRONMENT}..."
                script {
                    def tags    = params.TEST_SUITE == 'regression' ? '' : "--tags @${params.TEST_SUITE}"
                    def threads = params.PARALLEL ? '4' : '1'
                    sh """
                        mvn test \
                            -Denv=${params.ENVIRONMENT} \
                            -Dkarate.options="${tags}" \
                            -DforkCount=${threads}
                    """
                }
            }
        }

        // ── Stage 5: Publish Reports ───────────────────────────
        stage('Publish Reports') {
            steps {
                echo '📊 Publishing Cucumber HTML reports...'

                // Publish Karate Cucumber report
                publishHTML(target: [
                    allowMissing:          false,
                    alwaysLinkToLastBuild: true,
                    keepAll:               true,
                    reportDir:             'target/karate-reports',
                    reportFiles:           'karate-summary.html',
                    reportName:            'Karate API Test Report',
                    reportTitles:          'API Test Results'
                ])

                // Archive test results for JUnit integration
                junit 'target/surefire-reports/*.xml'

                echo '✔ Reports published successfully'
            }
        }
    }

    // ── Post Actions ───────────────────────────────────────────
    post {
        always {
            echo '🧹 Cleaning workspace...'
            // Archive raw Karate output
            archiveArtifacts artifacts: 'target/karate-reports/**/*',
                             allowEmptyArchive: true,
                             fingerprint: true
        }
        success {
            echo """
            ╔══════════════════════════════════════════╗
            ║   ✅  ALL API TESTS PASSED               ║
            ║   Environment : ${params.ENVIRONMENT}
            ║   Suite       : ${params.TEST_SUITE}
            ╚══════════════════════════════════════════╝
            """
        }
        failure {
            echo """
            ╔══════════════════════════════════════════╗
            ║   ❌  TESTS FAILED — Check reports       ║
            ║   Environment : ${params.ENVIRONMENT}
            ║   Suite       : ${params.TEST_SUITE}
            ╚══════════════════════════════════════════╝
            """
            // Send notification (configure email/Slack plugin in Jenkins)
            // emailext body: 'API tests failed. Check Jenkins report.',
            //          subject: "FAILED: Karate API Tests — ${params.ENVIRONMENT}",
            //          to: 'aftabsayyad1988@gmail.com'
        }
    }
}
